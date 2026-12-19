/** 
 * Result of IIntakeDocumentHandler.analyze(): is the extraction usable, and 
what needs a human. 
 */
public inherited sharing class ExtractionAnalysis {
    public Boolean isValid = true;
    public List<String> errors = new List<String>();
    public Decimal averageConfidence;
    public Boolean needsAttention = false;
    public Id accountId;
    public String draftJson;
    public void addError(String message) {
        isValid = false;
        errors.add(message);
    }
}
