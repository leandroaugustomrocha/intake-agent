public inherited sharing class LlmModelsSelector extends fflib_SObjectSelector implements ILlmModelsSelector {
    public static ILlmModelsSelector newInstance() {
        return (ILlmModelsSelector) Application.Selector.newInstance(Llm_Model__mdt.SObjectType);
    }
    public LlmModelsSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{
            Llm_Model__mdt.Id,
            Llm_Model__mdt.DeveloperName,
            Llm_Model__mdt.Model_Id__c,
            Llm_Model__mdt.Input_Usd_Per_Mtok__c,
            Llm_Model__mdt.Output_Usd_Per_Mtok__c
        };
    }
    public override Schema.SObjectType getSObjectType() {
        return Llm_Model__mdt.SObjectType;
    }
    public override String getOrderBy() {
        return 'DeveloperName';
    }
    public List<Llm_Model__mdt> selectByModelIds(Set<String> modelIds) {
        return (List<Llm_Model__mdt>) Database.query(
            newQueryFactory().setCondition('Model_Id__c IN :modelIds').toSOQL()
        );
    }
}
