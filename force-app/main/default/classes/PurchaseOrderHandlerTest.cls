@IsTest
private class PurchaseOrderHandlerTest {
    private static final String CLEAN_JSON =
        '{"poNumber":"PO-4471","orderDate":"2026-12-10","currencyCode":"BRL",' +
        '"buyer":{"name":"Acme Ltda","taxId":"12.345.678/0001-90"},' +
        '"lines":[{"sku":"SKU-M8","description":"Steel bolt M8","quantity":100,"unitPrice":1.5,"confidence":0.97}],' +
        '"confidence":{"poNumber":0.99,"orderDate":0.95,"buyer":0.9}}';
    private static fflib_ApexMocks mocks;
    private static IAccountsSelector accountsMock;
    private static IPricebookEntriesSelector entriesMock;
    private static IPricebooksSelector pricebooksMock;
    private static Id accountId = fflib_IDGenerator.generate(Account.SObjectType);
    private static Id productId = fflib_IDGenerator.generate(Product2.SObjectType);
    private static Id pricebookId = fflib_IDGenerator.generate(Pricebook2.SObjectType);
    private static Id entryId = fflib_IDGenerator.generate(PricebookEntry.SObjectType);
    private static PricebookEntry boltEntry() {
        return new PricebookEntry(
            Id = entryId,
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            UnitPrice = 1.40,
            Product2 = new Product2(Id = productId, Name = 'Steel bolt M8', ProductCode = 'SKU-M8')
        );
    }
    /** Creates the selector mocks and registers them in the Application factory. */
    private static void setUpMocks(List<Account> accounts, List<PricebookEntry> entries) {
        mocks = new fflib_ApexMocks();
        accountsMock = (IAccountsSelector) mocks.mock(IAccountsSelector.class);
        entriesMock = (IPricebookEntriesSelector) mocks.mock(IPricebookEntriesSelector.class);
        pricebooksMock = (IPricebooksSelector) mocks.mock(IPricebooksSelector.class);
        mocks.startStubbing();
        mocks.when(accountsMock.sObjectType()).thenReturn(Account.SObjectType);
        mocks.when(accountsMock.selectByTaxIds(new Set<String>{ '12345678000190' })).thenReturn(accounts);
        mocks.when(accountsMock.selectById(new Set<Id>{ accountId })).thenReturn(accounts);
        mocks.when(entriesMock.sObjectType()).thenReturn(PricebookEntry.SObjectType);
        mocks.when(entriesMock.selectActiveByProductCodes(pricebookId, new Set<String>{ 'SKU-M8' }))
            .thenReturn(entries);
        mocks.when(entriesMock.selectActiveByProductIds(pricebookId, new Set<Id>{ productId })).thenReturn(entries);
        mocks.when(pricebooksMock.sObjectType()).thenReturn(Pricebook2.SObjectType);
        mocks.when(pricebooksMock.selectStandardPricebookId()).thenReturn(pricebookId);
        mocks.stopStubbing();
        Application.Selector.setMock(accountsMock);
        Application.Selector.setMock(entriesMock);
        Application.Selector.setMock(pricebooksMock);
    }
    @IsTest
    static void analyze_cleanExtraction_matchesAccountAndProductWithoutFlags() {
        setUpMocks(new List<Account>{ new Account(Id = accountId) }, new List<PricebookEntry>{ boltEntry() });
        ExtractionAnalysis analysis = new PurchaseOrderHandler().analyze(CLEAN_JSON, 0.80);
        Assert.isTrue(analysis.isValid, 'A clean extraction should be valid');
        Assert.areEqual(accountId, analysis.accountId, 'Should match the account by tax id');
        Assert.isFalse(analysis.needsAttention, 'Nothing should need attention');
        Assert.areEqual(0.95, analysis.averageConfidence, 'Average of 0.99, 0.95, 0.90 and 0.97');
        PurchaseOrderDto draft = PurchaseOrderDto.parse(analysis.draftJson);
        Assert.areEqual(productId, draft.lines[0].productId, 'Should match the product by SKU');
        Assert.areEqual('Steel bolt M8', draft.lines[0].productName, 'Should copy the product name');
    }
    @IsTest
    static void analyze_unknownSkuAndLowConfidence_flagsLineForReview() {
        setUpMocks(new List<Account>{ new Account(Id = accountId) }, new List<PricebookEntry>());
        String lowConfidenceJson = CLEAN_JSON.replace('"confidence":0.97', '"confidence":0.40');
        ExtractionAnalysis analysis = new PurchaseOrderHandler().analyze(lowConfidenceJson, 0.80);
        Assert.isTrue(analysis.isValid, 'Low confidence does not make the extraction invalid');
        Assert.isTrue(analysis.needsAttention, 'The request should need attention');
        PurchaseOrderDto draft = PurchaseOrderDto.parse(analysis.draftJson);
        Assert.isTrue(draft.lines[0].needsReview, 'The line should be flagged');
        Assert.isNull(draft.lines[0].productId, 'An unknown SKU has no product');
    }
    @IsTest
    static void analyze_malformedJson_returnsError() {
        ExtractionAnalysis analysis = new PurchaseOrderHandler().analyze('this is not json', 0.80);
        Assert.isFalse(analysis.isValid, 'Malformed JSON must be invalid');
        Assert.areEqual(1, analysis.errors.size(), 'Should explain the problem');
    }
    @IsTest
    static void analyze_noLines_returnsError() {
        ExtractionAnalysis analysis = new PurchaseOrderHandler().analyze('{"poNumber":"PO-1","lines":[]}', 0.80);
        Assert.isFalse(analysis.isValid, 'An order without lines is invalid');
        Assert.isTrue(analysis.errors[0].contains('No line items'), 'Should say that lines are missing');
    }
    @IsTest
    static void approve_validDraft_registersOrderItemAndLink() {
        setUpMocks(new List<Account>{ new Account(Id = accountId) }, new List<PricebookEntry>{ boltEntry() });
        fflib_ISObjectUnitOfWork uowMock = (fflib_ISObjectUnitOfWork) mocks.mock(fflib_ISObjectUnitOfWork.class);
        Id requestId = fflib_IDGenerator.generate(Intake_Request__c.SObjectType);
        // Name is an auto number (read only): JSON.deserialize is the way to set it in memory.
        Intake_Request__c request = (Intake_Request__c) JSON.deserialize(
            '{"attributes":{"type":"Intake_Request__c"},"Id":"' + requestId + '","Name":"IR-00042"}',
            Intake_Request__c.class
        );
        String approvedJson =
            '{"poNumber":"PO-4471","orderDate":"2026-12-10","accountId":"' +
            accountId +
            '","lines":[{"description":"Steel bolt M8","quantity":100,"unitPrice":1.5,"productId":"' +
            productId +
            '"}]}';
        SObject created = new PurchaseOrderHandler().approve(request, approvedJson, uowMock);
        Assert.areEqual(accountId, created.get('AccountId'), 'The order belongs to the chosen account');
        ((fflib_ISObjectUnitOfWork) mocks.verify(uowMock, 1))
            .registerNew(
                fflib_Match.sObjectWith(
                    new Map<SObjectField, Object>{
                        Order.AccountId => accountId,
                        Order.Pricebook2Id => pricebookId,
                        Order.Status => 'Draft',
                        Order.PoNumber => 'PO-4471',
                        Order.Description => 'Created by Intake Agent from IR-00042'
                    }
                )
            );
        ((fflib_ISObjectUnitOfWork) mocks.verify(uowMock, 1))
            .registerNew(
                fflib_Match.sObjectWith(
                    new Map<SObjectField, Object>{
                        OrderItem.PricebookEntryId => entryId,
                        OrderItem.Description => 'Steel bolt M8'
                    }
                ),
                (Schema.SObjectField) fflib_Match.eq(OrderItem.OrderId),
                fflib_Match.anySObject()
            );
        ((fflib_ISObjectUnitOfWork) mocks.verify(uowMock, 1))
            .registerRelationship(
                fflib_Match.sObjectWithId(requestId),
                (Schema.SObjectField) fflib_Match.eq(Intake_Request__c.Order__c),
                fflib_Match.anySObject()
            );
    }
    @IsTest
    static void approve_accountNotVisible_throwsFriendlyError() {
        setUpMocks(new List<Account>(), new List<PricebookEntry>{ boltEntry() });
        fflib_ISObjectUnitOfWork uowMock = (fflib_ISObjectUnitOfWork) mocks.mock(fflib_ISObjectUnitOfWork.class);
        String approvedJson =
            '{"accountId":"' +
            accountId +
            '","lines":[{"description":"Bolt","quantity":1,"productId":"' +
            productId +
            '"}]}';
        try {
            new PurchaseOrderHandler().approve(new Intake_Request__c(), approvedJson, uowMock);
            Assert.fail('Expected an IntakeException');
        } catch (IntakeException e) {
            Assert.areEqual(
                'The chosen account does not exist or you cannot access it.',
                e.getMessage(),
                'Wrong message'
            );
        }
    }
    @IsTest
    static void approve_withoutAccount_throwsFriendlyError() {
        fflib_ApexMocks localMocks = new fflib_ApexMocks();
        fflib_ISObjectUnitOfWork uowMock = (fflib_ISObjectUnitOfWork) localMocks.mock(fflib_ISObjectUnitOfWork.class);
        String approvedJson = '{"lines":[{"description":"Bolt","quantity":1,"productId":"' + productId + '"}]}';
        try {
            new PurchaseOrderHandler().approve(new Intake_Request__c(), approvedJson, uowMock);
            Assert.fail('Expected an IntakeException');
        } catch (IntakeException e) {
            Assert.areEqual('Choose the customer account before approving.', e.getMessage(), 'Wrong message');
        }
    }
    @IsTest
    static void normalizeTaxId_formattedCnpj_keepsLettersAndDigits() {
        Assert.areEqual(
            '12345678000190',
            PurchaseOrderHandler.normalizeTaxId('12.345.678/0001-90'),
            'Should strip symbols'
        );
        Assert.isNull(PurchaseOrderHandler.normalizeTaxId(null), 'Null stays null');
    }
}
