@IsTest
private class ConfigurationSelectorsTest {
    @IsTest
    static void selectActiveByDeveloperName_purchaseOrder_returnsWholePrompt() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            Intake_Document_Type__mdt docType = IntakeDocumentTypesSelector.newInstance()
                .selectActiveByDeveloperName('Purchase_Order');
            Assert.isNotNull(docType, 'The Purchase_Order record should be deployed');
            Assert.areEqual('PurchaseOrderHandler', docType.Handler_Class__c, 'Wrong handler');
            Assert.isTrue(docType.Prompt__c.length() > 255, 'SOQL returns the whole long text field');
        }
    }
    @IsTest
    static void selectAllActive_returnsPurchaseOrder() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            Set<String> names = new Set<String>();
            for (Intake_Document_Type__mdt docType : IntakeDocumentTypesSelector.newInstance().selectAllActive()) {
                names.add(docType.DeveloperName);
            }
            Assert.isTrue(names.contains('Purchase_Order'), 'Purchase_Order should be active');
        }
    }
    @IsTest
    static void selectByModelIds_haiku_returnsPrices() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            List<Llm_Model__mdt> models = LlmModelsSelector.newInstance()
                .selectByModelIds(new Set<String>{ 'claude-haiku-5-5' });
            Assert.areEqual(1, models.size(), 'Should find Haiku');
            Assert.areEqual(0.10, models[0].Input_Usd_Per_Mtok__c, 'Wrong input price');
        }
    }
}
