/**
 * Everything specific to purchase orders: checks Claude's JSON, matches the customer and the products, flags what needs a human and builds the Order.
 */
public inherited sharing class PurchaseOrderHandler implements IIntakeDocumentHandler {
    private static final Decimal DEFAULT_THRESHOLD = 0.80;
    public ExtractionAnalysis analyze(String extractedJson, Decimal confidenceThreshold) {
        ExtractionAnalysis analysis = new ExtractionAnalysis();
        PurchaseOrderDto po;
        try {
            po = PurchaseOrderDto.parse(extractedJson);
        } catch (JSONException e) {
            analysis.addError('The answer is not a valid purchase order: ' + e.getMessage());
            return analysis;
        }
        if (po == null || po.lines == null || po.lines.isEmpty()) {
            analysis.addError('No line items were found in the document.');
            return analysis;
        }
        Decimal threshold = confidenceThreshold == null ? DEFAULT_THRESHOLD : confidenceThreshold;
        po.accountId = findAccountId(po.buyer);
        matchProducts(po.lines);
        flagForReview(po, threshold);
        analysis.accountId = po.accountId;
        analysis.averageConfidence = averageConfidence(po);
        analysis.needsAttention = needsAttention(po);
        analysis.draftJson = JSON.serialize(po, true);
        return analysis;
    }
    public SObject approve(Intake_Request__c request, String approvedJson, fflib_ISObjectUnitOfWork uow) {
        PurchaseOrderDto po = PurchaseOrderDto.parse(approvedJson);
        validateForApproval(po);
        if (AccountsSelector.newInstance().selectById(new Set<Id>{ po.accountId }).isEmpty()) {
            throw new IntakeException('The chosen account does not exist or you cannot access it.');
        }
        Id pricebookId = PricebooksSelector.newInstance().selectStandardPricebookId();
        Map<Id, PricebookEntry> entriesByProductId = new Map<Id, PricebookEntry>();
        for (
            PricebookEntry entry : PricebookEntriesSelector.newInstance()
                .selectActiveByProductIds(pricebookId, productIdsOf(po.lines))
        ) {
            entriesByProductId.put(entry.Product2Id, entry);
        }
        Order newOrder = new Order(
            AccountId = po.accountId,
            Pricebook2Id = pricebookId,
            EffectiveDate = String.isBlank(po.orderDate) ? Date.today() : Date.valueOf(po.orderDate),
            Status = 'Draft',
            PoNumber = po.poNumber?.left(80),
            Description = 'Created by Intake Agent from ' + request.Name
        );
        uow.registerNew(newOrder);
        for (PurchaseOrderDto.Line line : po.lines) {
            PricebookEntry entry = entriesByProductId.get(line.productId);
            if (entry == null) {
                throw new IntakeException(
                    'Product ' +
                        (line.productName ?? String.valueOf(line.productId)) +
                        ' has no active price in the standard price book.'
                );
            }
            uow.registerNew(
                new OrderItem(
                    PricebookEntryId = entry.Id,
                    Quantity = line.quantity,
                    UnitPrice = line.unitPrice ?? entry.UnitPrice,
                    Description = line.description?.left(255)
                ),
                OrderItem.OrderId,
                newOrder
            );
        }
        uow.registerRelationship(request, Intake_Request__c.Order__c, newOrder);
        return newOrder;
    }
    private Id findAccountId(PurchaseOrderDto.Party buyer) {
        String taxId = normalizeTaxId(buyer?.taxId);
        if (String.isBlank(taxId)) {
            return null;
        }
        List<Account> accounts = AccountsSelector.newInstance().selectByTaxIds(new Set<String>{ taxId });
        // Two accounts with the same tax id is ambiguous: let the reviewer choose.
        return accounts.size() == 1 ? accounts[0].Id : null;
    }
    private void matchProducts(List<PurchaseOrderDto.Line> lines) {
        Set<String> skus = new Set<String>();
        for (PurchaseOrderDto.Line line : lines) {
            if (String.isNotBlank(line.sku)) {
                skus.add(line.sku.trim());
            }
        }
        if (skus.isEmpty()) {
            return;
        }
        Id pricebookId = PricebooksSelector.newInstance().selectStandardPricebookId();
        Map<String, PricebookEntry> entriesBySku = new Map<String, PricebookEntry>();
        for (
            PricebookEntry entry : PricebookEntriesSelector.newInstance().selectActiveByProductCodes(pricebookId, skus)
        ) {
            entriesBySku.put(entry.Product2.ProductCode.toUpperCase(), entry);
        }
        for (PurchaseOrderDto.Line line : lines) {
            PricebookEntry entry = String.isBlank(line.sku) ? null : entriesBySku.get(line.sku.trim().toUpperCase());
            if (entry != null) {
                line.productId = entry.Product2Id;
                line.productName = entry.Product2.Name;
                line.unitPrice = line.unitPrice ?? entry.UnitPrice;
            }
        }
    }
    private void flagForReview(PurchaseOrderDto po, Decimal threshold) {
        po.needsReview = new PurchaseOrderDto.HeaderFlags();
        po.needsReview.poNumber = isLow(po.confidence?.poNumber, threshold) || String.isBlank(po.poNumber);
        po.needsReview.orderDate = isLow(po.confidence?.orderDate, threshold) || String.isBlank(po.orderDate);
        po.needsReview.buyer = isLow(po.confidence?.buyer, threshold) || po.accountId == null;
        for (PurchaseOrderDto.Line line : po.lines) {
            line.needsReview =
                isLow(line.confidence, threshold) ||
                line.productId == null ||
                line.quantity == null ||
                line.quantity <= 0;
        }
    }
    private Boolean needsAttention(PurchaseOrderDto po) {
        Boolean result = po.needsReview.poNumber || po.needsReview.orderDate || po.needsReview.buyer;
        for (PurchaseOrderDto.Line line : po.lines) {
            result = result || line.needsReview;
        }
        return result;
    }
    private Decimal averageConfidence(PurchaseOrderDto po) {
        List<Decimal> scores = new List<Decimal>{
            po.confidence?.poNumber,
            po.confidence?.orderDate,
            po.confidence?.buyer
        };
        for (PurchaseOrderDto.Line line : po.lines) {
            scores.add(line.confidence);
        }
        Decimal total = 0;
        Integer count = 0;
        for (Decimal score : scores) {
            if (score != null) {
                total += score;
                count++;
            }
        }
        return count == 0 ? null : (total / count).setScale(2, System.RoundingMode.HALF_UP);
    }
    private static void validateForApproval(PurchaseOrderDto po) {
        if (po.accountId == null) {
            throw new IntakeException('Choose the customer account before approving.');
        }
        if (po.lines == null || po.lines.isEmpty()) {
            throw new IntakeException('The order needs at least one line.');
        }
        for (PurchaseOrderDto.Line line : po.lines) {
            if (line.productId == null) {
                throw new IntakeException('Choose a product for "' + line.description + '".');
            }
            if (line.quantity == null || line.quantity <= 0) {
                throw new IntakeException('Quantity must be greater than zero for "' + line.description + '".');
            }
        }
        if (String.isNotBlank(po.orderDate)) {
            try {
                Date.valueOf(po.orderDate);
            } catch (TypeException e) {
                throw new IntakeException('Order date must use the YYYY-MM-DD format.');
            }
        }
    }
    private static Set<Id> productIdsOf(List<PurchaseOrderDto.Line> lines) {
        Set<Id> productIds = new Set<Id>();
        for (PurchaseOrderDto.Line line : lines) {
            productIds.add(line.productId);
        }
        return productIds;
    }
    private static Boolean isLow(Decimal confidence, Decimal threshold) {
        return confidence == null || confidence < threshold;
    }
    @TestVisible
    private static String normalizeTaxId(String taxId) {
        return taxId?.replaceAll('[^0-9A-Za-z]', '');
    }
}
