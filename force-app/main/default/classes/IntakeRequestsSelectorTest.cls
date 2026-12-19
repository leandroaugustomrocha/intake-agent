@IsTest
private class IntakeRequestsSelectorTest {
    @IsTest
    static void selectById_twoHundredRequests_returnsAllWithFields() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            List<Intake_Request__c> requests = new List<Intake_Request__c>();
            for (Integer i = 0; i < 200; i++) {
                Intake_Request__c request = IntakeTestData.newRequest(IntakeRequests.STATUS_READY);
                request.Draft_Json__c = '{"poNumber":"PO-' + i + '"}';
                requests.add(request);
            }
            Database.insert(requests, AccessLevel.USER_MODE);
            Set<Id> ids = new Map<Id, Intake_Request__c>(requests).keySet();
            Test.startTest();
            List<Intake_Request__c> found = IntakeRequestsSelector.newInstance().selectById(ids);
            Test.stopTest();
            Assert.areEqual(200, found.size(), 'Should return every request');
            Assert.areEqual(IntakeRequests.STATUS_READY, found[0].Status__c, 'Should read Status__c');
            Assert.isTrue(found[0].Draft_Json__c.startsWith('{"poNumber"'), 'Should read long text fields');
        }
    }
}
