@IsTest
private class CatalogSelectorsTest {
    @IsTest
    static void selectByTaxIds_matchingAccount_returnsIt() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            Account customer = new Account(Name = 'Acme Ltda', Tax_Id__c = '12345678000190');
            Database.insert(customer, AccessLevel.USER_MODE);
            List<Account> found = AccountsSelector.newInstance().selectByTaxIds(new Set<String>{ '12345678000190' });
            Assert.areEqual(1, found.size(), 'Should find one account');
            Assert.areEqual(customer.Id, found[0].Id, 'Should find the right account');
        }
    }
    @IsTest
    static void pricebookEntries_activeProduct_matchByCodeAndById() {
        Product2 bolt = IntakeTestData.createProduct('Steel bolt M8', 'SKU-M8', 1.50);
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            Id pricebookId = PricebooksSelector.newInstance().selectStandardPricebookId();
            List<PricebookEntry> byCode = PricebookEntriesSelector.newInstance()
                .selectActiveByProductCodes(pricebookId, new Set<String>{ 'SKU-M8' });
            List<PricebookEntry> byId = PricebookEntriesSelector.newInstance()
                .selectActiveByProductIds(pricebookId, new Set<Id>{ bolt.Id });
            Assert.areEqual(1, byCode.size(), 'Should match by product code');
            Assert.areEqual('Steel bolt M8', byCode[0].Product2.Name, 'Should bring the product name');
            Assert.areEqual(bolt.Id, byId[0].Product2Id, 'Should match by product Id');
        }
    }
}
