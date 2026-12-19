public inherited sharing class PricebookEntriesSelector extends fflib_SObjectSelector implements IPricebookEntriesSelector {
    public static IPricebookEntriesSelector newInstance() {
        return (IPricebookEntriesSelector) Application.Selector.newInstance(PricebookEntry.SObjectType);
    }
    public PricebookEntriesSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{
            PricebookEntry.Id,
            PricebookEntry.Pricebook2Id,
            PricebookEntry.Product2Id,
            PricebookEntry.UnitPrice,
            PricebookEntry.IsActive
        };
    }
    public override Schema.SObjectType getSObjectType() {
        return PricebookEntry.SObjectType;
    }
    public List<PricebookEntry> selectActiveByProductCodes(Id pricebookId, Set<String> productCodes) {
        return (List<PricebookEntry>) Database.query(
            withProductFields()
                .setCondition(
                    'Pricebook2Id = :pricebookId AND IsActive = true AND Product2.ProductCode IN :productCodes'
                )
                .toSOQL()
        );
    }
    public List<PricebookEntry> selectActiveByProductIds(Id pricebookId, Set<Id> productIds) {
        return (List<PricebookEntry>) Database.query(
            withProductFields()
                .setCondition('Pricebook2Id = :pricebookId AND IsActive = true AND Product2Id IN :productIds')
                .toSOQL()
        );
    }
    private fflib_QueryFactory withProductFields() {
        return newQueryFactory().selectField('Product2.Name').selectField('Product2.ProductCode');
    }
}
