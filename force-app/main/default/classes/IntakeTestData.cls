/**
 * Test data factory. Setup data is written in SYSTEM_MODE on purpose: since API 67, DML runs in user mode by default, and the test runner may lack access to new fields.
 */
@IsTest
public class IntakeTestData {
    public static final String PERMISSION_SET_NAME = 'Intake_Agent_User';
    /** Standard User with the app permission set. Tests run as this user to prove the security setup. */
    public static User createIntakeUser() {
        User intakeUser;
        // runAs separates setup DML (User, PermissionSetAssignment) from business DML: no MIXED_DML_OPERATION.
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Profile standardProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' WITH SYSTEM_MODE LIMIT 1];
            String uniqueKey = String.valueOf(Math.abs(Crypto.getRandomInteger()));
            intakeUser = new User(
                Alias = 'intake',
                Email = 'intake.reviewer@example.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'Reviewer',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = standardProfile.Id,
                TimeZoneSidKey = 'America/Sao_Paulo',
                Username = 'intake.reviewer.' + uniqueKey + '@example.com'
            );
            Database.insert(intakeUser, AccessLevel.SYSTEM_MODE);
            PermissionSet permissionSet = [
                SELECT Id
                FROM PermissionSet
                WHERE Name = :PERMISSION_SET_NAME
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            Database.insert(
                new PermissionSetAssignment(AssigneeId = intakeUser.Id, PermissionSetId = permissionSet.Id),
                AccessLevel.SYSTEM_MODE
            );
        }
        return intakeUser;
    }
    /** Active product with a price in the standard price book. */
    public static Product2 createProduct(String name, String productCode, Decimal unitPrice) {
        Product2 product = new Product2(Name = name, ProductCode = productCode, IsActive = true);
        Database.insert(product, AccessLevel.SYSTEM_MODE);
        Database.insert(
            new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = product.Id,
                UnitPrice = unitPrice,
                IsActive = true
            ),
            AccessLevel.SYSTEM_MODE
        );
        return product;
    }
    public static Intake_Request__c newRequest(String status) {
        return new Intake_Request__c(
            Document_Type__c = 'Purchase_Order',
            Status__c = status,
            Source__c = IntakeRequests.SOURCE_UPLOAD
        );
    }
}
