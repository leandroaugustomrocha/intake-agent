trigger IntakeRequestsTrigger on Intake_Request__c(before insert, before update, after insert, after update) {
    fflib_SObjectDomain.triggerHandler(IntakeRequests.class);
}
