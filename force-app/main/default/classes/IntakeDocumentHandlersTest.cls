@IsTest
private class IntakeDocumentHandlersTest {
    @IsTest
    static void newInstance_configuredClass_returnsHandler() {
        IIntakeDocumentHandler handler = IntakeDocumentHandlers.newInstance('PurchaseOrderHandler');
        Assert.isInstanceOfType(handler, PurchaseOrderHandler.class, 'Should build the configured class');
    }
    @IsTest
    static void newInstance_unknownClass_throwsIntakeException() {
        try {
            IntakeDocumentHandlers.newInstance('NoSuchHandler');
            Assert.fail('Expected an IntakeException');
        } catch (IntakeException e) {
            Assert.isTrue(e.getMessage().contains('NoSuchHandler'), 'Should name the missing class');
        }
    }
    @IsTest
    static void newInstance_classWithoutInterface_throwsIntakeException() {
        try {
            IntakeDocumentHandlers.newInstance('ExtractionAnalysis');
            Assert.fail('Expected an IntakeException');
        } catch (IntakeException e) {
            Assert.isTrue(e.getMessage().contains('IIntakeDocumentHandler'), 'Should explain the contract');
        }
    }
}
