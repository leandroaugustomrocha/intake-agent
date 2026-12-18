/** * Raised when an LLM call fails. isRetryable tells the caller whether * trying again later can work (rate limit, overload, network timeout). */ public inherited sharing class LlmException extends Exception {
    public Boolean isRetryable = false;
    public LlmException(String message, Boolean isRetryable) {
        this(message);
        this.isRetryable = isRetryable;
    }
}
