/** * What a provider returns: the JSON text plus usage numbers for cost tracking. */ public inherited sharing class LlmResponse {
    public String json;
    public String model;
    public String stopReason;
    public Integer inputTokens;
    public Integer outputTokens;
    public Long latencyMs;
}
