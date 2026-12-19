/**
 * Domain for Intake_Request__c: defaults, validation and the status constants every other layer uses.
 */
public inherited sharing class IntakeRequests extends fflib_SObjectDomain implements IIntakeRequests {
    public static final String STATUS_NEW = 'New';
    public static final String STATUS_PROCESSING = 'Processing';
    public static final String STATUS_READY = 'Ready for Review';
    public static final String STATUS_APPROVED = 'Approved';
    public static final String STATUS_REJECTED = 'Rejected';
    public static final String STATUS_FAILED = 'Failed';
    public static final String SOURCE_UPLOAD = 'Upload';
    public static final String SOURCE_AGENT = 'Agent';
    public static IIntakeRequests newInstance(List<Intake_Request__c> records) {
        return (IIntakeRequests) Application.Domain.newInstance(records);
    }
    public IntakeRequests(List<Intake_Request__c> records) {
        super(records);
    }
    public override void onApplyDefaults() {
        for (Intake_Request__c request : (List<Intake_Request__c>) Records) {
            if (request.Status__c == null) {
                request.Status__c = STATUS_NEW;
            }
            if (request.Source__c == null) {
                request.Source__c = SOURCE_UPLOAD;
            }
            if (request.Attempts__c == null) {
                request.Attempts__c = 0;
            }
        }
    }
    public override void onValidate() {
        for (Intake_Request__c request : (List<Intake_Request__c>) Records) {
            if (String.isBlank(request.Document_Type__c)) {
                request.Document_Type__c.addError(
                    error('Document type is required.', request, Intake_Request__c.Document_Type__c)
                );
            }
        }
    }
    public override void onValidate(Map<Id, SObject> existingRecords) {
        for (Intake_Request__c request : (List<Intake_Request__c>) Records) {
            Intake_Request__c previous = (Intake_Request__c) existingRecords.get(request.Id);
            Boolean wasClosed = previous.Status__c == STATUS_APPROVED || previous.Status__c == STATUS_REJECTED;
            if (wasClosed && request.Status__c != previous.Status__c) {
                request.Status__c.addError(
                    error('Approved or rejected requests cannot change status.', request, Intake_Request__c.Status__c)
                );
            }
        }
    }
    public class Constructor implements fflib_SObjectDomain.IConstructable {
        public fflib_SObjectDomain construct(List<SObject> records) {
            return new IntakeRequests(records);
        }
    }
}
