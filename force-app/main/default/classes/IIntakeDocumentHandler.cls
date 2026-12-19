/**
 * One implementation per document type (Strategy pattern). The class name is
 * stored in Intake_Document_Type__mdt.Handler_Class__c.
 */
public interface IIntakeDocumentHandler {
    /** Validates the JSON returned by the model and builds the draft shown
     to the reviewer. */
    ExtractionAnalysis analyze(String extractedJson, Decimal confidenceThreshold);
    /** Registers the business records (for example an Order) for the
     approved data. */
    SObject approve(Intake_Request__c request, String approvedJson, fflib_ISObjectUnitOfWork uow);
}
