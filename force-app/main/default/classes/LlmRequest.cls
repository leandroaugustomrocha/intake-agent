/** * Everything a provider needs to run one structured extraction. */ public inherited sharing class LlmRequest {
    public String model;
    public String systemPrompt;
    public String userMessage;
    public String pdfBase64;
    public String jsonSchema;
    public Integer maxTokens;
}
