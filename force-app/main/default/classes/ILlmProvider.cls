/** * Contract for any LLM vendor. The rest of the app depends on this * interface, never on a concrete provider (Strategy pattern). */ public interface ILlmProvider {
    LlmResponse extract(LlmRequest request);
}
