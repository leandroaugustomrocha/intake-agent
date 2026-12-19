public inherited sharing class AccountsSelector extends fflib_SObjectSelector implements IAccountsSelector {
    public static IAccountsSelector newInstance() {
        return (IAccountsSelector) Application.Selector.newInstance(Account.SObjectType);
    }
    public AccountsSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{ Account.Id, Account.Name, Account.Tax_Id__c };
    }
    public override Schema.SObjectType getSObjectType() {
        return Account.SObjectType;
    }
    public List<Account> selectByTaxIds(Set<String> taxIds) {
        return (List<Account>) Database.query(newQueryFactory().setCondition('Tax_Id__c IN :taxIds').toSOQL());
    }
    public List<Account> selectById(Set<Id> ids) {
        return (List<Account>) selectSObjectsById(ids);
    }
}
