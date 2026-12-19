public inherited sharing class IntakeRequestsSelector extends fflib_SObjectSelector implements IIntakeRequestsSelector {
    public static IIntakeRequestsSelector newInstance() {
        return (IIntakeRequestsSelector) Application.Selector.newInstance(Intake_Request__c.SObjectType);
    }
    public IntakeRequestsSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{
            Intake_Request__c.Id,
            Intake_Request__c.Name,
            Intake_Request__c.Status__c,
            Intake_Request__c.Source__c,
            Intake_Request__c.Document_Type__c,
            Intake_Request__c.Content_Document_Id__c,
            Intake_Request__c.Content_Version_Id__c,
            Intake_Request__c.Extracted_Json__c,
            Intake_Request__c.Draft_Json__c,
            Intake_Request__c.Approved_Json__c,
            Intake_Request__c.Error_Message__c,
            Intake_Request__c.Attempts__c,
            Intake_Request__c.Account__c,
            Intake_Request__c.Order__c
        };
    }
    public override Schema.SObjectType getSObjectType() {
        return Intake_Request__c.SObjectType;
    }
    public List<Intake_Request__c> selectById(Set<Id> ids) {
        return (List<Intake_Request__c>) selectSObjectsById(ids);
    }
}
