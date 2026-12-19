/**
 * Reads Intake_Document_Type__mdt with SOQL on purpose: getInstance() and getAll() return only the first 255 characters of long text fields such as Prompt__c.
 */
public inherited sharing class IntakeDocumentTypesSelector extends fflib_SObjectSelector implements IIntakeDocumentTypesSelector {
    public static IIntakeDocumentTypesSelector newInstance() {
        return (IIntakeDocumentTypesSelector) Application.Selector.newInstance(Intake_Document_Type__mdt.SObjectType);
    }
    public IntakeDocumentTypesSelector() {
        super(false, DataAccess.USER_MODE);
    }
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{
            Intake_Document_Type__mdt.Id,
            Intake_Document_Type__mdt.DeveloperName,
            Intake_Document_Type__mdt.MasterLabel,
            Intake_Document_Type__mdt.Active__c,
            Intake_Document_Type__mdt.Prompt__c,
            Intake_Document_Type__mdt.Prompt_Version__c,
            Intake_Document_Type__mdt.Json_Schema__c,
            Intake_Document_Type__mdt.Model__c,
            Intake_Document_Type__mdt.Fallback_Model__c,
            Intake_Document_Type__mdt.Max_Tokens__c,
            Intake_Document_Type__mdt.Confidence_Threshold__c,
            Intake_Document_Type__mdt.Handler_Class__c
        };
    }
    public override Schema.SObjectType getSObjectType() {
        return Intake_Document_Type__mdt.SObjectType;
    }
    public override String getOrderBy() {
        return 'MasterLabel';
    }
    public Intake_Document_Type__mdt selectActiveByDeveloperName(String developerName) {
        List<Intake_Document_Type__mdt> types = (List<Intake_Document_Type__mdt>) Database.query(
            newQueryFactory().setCondition('DeveloperName = :developerName AND Active__c = true').setLimit(1).toSOQL()
        );
        return types.isEmpty() ? null : types[0];
    }
    public List<Intake_Document_Type__mdt> selectAllActive() {
        return (List<Intake_Document_Type__mdt>) Database.query(
            newQueryFactory().setCondition('Active__c = true').toSOQL()
        );
    }
}
