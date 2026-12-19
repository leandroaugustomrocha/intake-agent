public inherited sharing class PricebooksSelector extends fflib_SObjectSelector implements IPricebooksSelector {
    public static IPricebooksSelector newInstance() {
        return (IPricebooksSelector) Application.Selector.newInstance(Pricebook2.SObjectType);
    }
    public PricebooksSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{ Pricebook2.Id, Pricebook2.Name, Pricebook2.IsStandard };
    }
    public override Schema.SObjectType getSObjectType() {
        return Pricebook2.SObjectType;
    }
    public Id selectStandardPricebookId() {
        // Apex tests cannot query the standard price book, so the platform gives its Id.
        if (Test.isRunningTest()) {
            return Test.getStandardPricebookId();
        }
        List<Pricebook2> books = (List<Pricebook2>) Database.query(
            newQueryFactory().setCondition('IsStandard = true').setLimit(1).toSOQL()
        );
        return books.isEmpty() ? null : books[0].Id;
    }
}
