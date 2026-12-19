@IsTest
private class IntakeRequestsTest {
    @IsTest
    static void onApplyDefaults_twoHundredNewRecords_setsStatusSourceAndAttempts() {
        List<Intake_Request__c> requests = new List<Intake_Request__c>();
        for (Integer i = 0; i < 200; i++) {
            requests.add(new Intake_Request__c(Document_Type__c = 'Purchase_Order'));
        }
        fflib_SObjectDomain.Test.Database.onInsert(requests);
        fflib_SObjectDomain.triggerHandler(IntakeRequests.class);
        for (Intake_Request__c request : requests) {
            Assert.areEqual(IntakeRequests.STATUS_NEW, request.Status__c, 'Status should default to New');
            Assert.areEqual(IntakeRequests.SOURCE_UPLOAD, request.Source__c, 'Source should default to Upload');
            Assert.areEqual(0, request.Attempts__c, 'Attempts should start at zero');
        }
        Assert.areEqual(0, fflib_SObjectDomain.Errors.getAll().size(), 'Valid records should have no errors');
    }
    @IsTest
    static void onValidate_missingDocumentType_logsFieldError() {
        Intake_Request__c request = new Intake_Request__c();
        fflib_SObjectDomain.Test.Database.onInsert(new List<Intake_Request__c>{ request });
        fflib_SObjectDomain.triggerHandler(IntakeRequests.class);
        List<fflib_SObjectDomain.Error> errors = fflib_SObjectDomain.Errors.getAll();
        Assert.areEqual(1, errors.size(), 'Should log one error');
        Assert.areEqual(
            Intake_Request__c.Document_Type__c,
            ((fflib_SObjectDomain.FieldError) errors[0]).field,
            'The error should point to Document Type'
        );
    }
    @IsTest
    static void onValidate_changingApprovedStatus_logsFieldError() {
        Id requestId = fflib_IDGenerator.generate(Intake_Request__c.SObjectType);
        Intake_Request__c previous = new Intake_Request__c(
            Id = requestId,
            Document_Type__c = 'Purchase_Order',
            Status__c = IntakeRequests.STATUS_APPROVED
        );
        Intake_Request__c changed = new Intake_Request__c(
            Id = requestId,
            Document_Type__c = 'Purchase_Order',
            Status__c = IntakeRequests.STATUS_PROCESSING
        );
        fflib_SObjectDomain.Test.Database.onUpdate(
            new List<Intake_Request__c>{ changed },
            new Map<Id, SObject>{ requestId => previous }
        );
        fflib_SObjectDomain.triggerHandler(IntakeRequests.class);
        List<fflib_SObjectDomain.Error> errors = fflib_SObjectDomain.Errors.getAll();
        Assert.areEqual(1, errors.size(), 'Should log one error');
        Assert.areEqual('Approved or rejected requests cannot change status.', errors[0].message, 'Wrong message');
    }
    @IsTest
    static void trigger_insertWithoutDocumentType_isBlocked() {
        Database.SaveResult result = Database.insert(new Intake_Request__c(), false, AccessLevel.SYSTEM_MODE);
        Assert.isFalse(result.isSuccess(), 'The trigger should block the insert');
        Assert.isTrue(
            result.getErrors()[0].getMessage().contains('Document type is required'),
            'Should explain what is missing'
        );
    }
}
