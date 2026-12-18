/**
 * Calls the Claude Messages API through the Anthropic_API Named Credential.
 * The API key never appears in code: the External Credential adds the
 * x-api-key header at run time.
 */
public inherited sharing class AnthropicProvider implements ILlmProvider {
    private static final String ENDPOINT = 'callout:Anthropic_API/v1/messages';
    private static final String API_VERSION = '2023-06-01';
    private static final Integer TIMEOUT_MS = 120000;
    private static final Set<Integer> RETRYABLE_STATUS_CODES = new Set<Integer>{ 408, 429, 500, 502, 503, 504, 529 };

    public LlmResponse extract(LlmRequest request) {
        HttpRequest httpRequest = new HttpRequest();
        httpRequest.setEndpoint(ENDPOINT);
        httpRequest.setMethod('POST');
        httpRequest.setTimeout(TIMEOUT_MS);
        httpRequest.setHeader('Content-Type', 'application/json');
        httpRequest.setHeader('anthropic-version', API_VERSION);
        httpRequest.setBody(JSON.serialize(buildBody(request)));

        Long startedAt = System.currentTimeMillis();
        HttpResponse httpResponse;
        try {
            httpResponse = new Http().send(httpRequest);
        } catch (System.CalloutException e) {
            throw new LlmException('Could not reach the Claude API: ' + e.getMessage(), true);
        }
        Long latencyMs = System.currentTimeMillis() - startedAt;

        Integer statusCode = httpResponse.getStatusCode();
        if (statusCode != 200) {
            throw new LlmException(
                'Claude API returned HTTP ' + statusCode + ': ' + readErrorMessage(httpResponse.getBody()),
                RETRYABLE_STATUS_CODES.contains(statusCode)
            );
        }
        return parseResponse(httpResponse.getBody(), latencyMs);
    }

    private Map<String, Object> buildBody(LlmRequest request) {
        List<Object> content = new List<Object>();
        if (String.isNotBlank(request.pdfBase64)) {
            // Anthropic recommends sending the PDF before the instructions.
            content.add(
                new Map<String, Object>{
                    'type' => 'document',
                    'source' => new Map<String, Object>{
                        'type' => 'base64',
                        'media_type' => 'application/pdf',
                        'data' => request.pdfBase64
                    }
                }
            );
        }
        content.add(new Map<String, Object>{ 'type' => 'text', 'text' => request.userMessage });

        return new Map<String, Object>{
            'model' => request.model,
            'max_tokens' => request.maxTokens,
            'system' => request.systemPrompt,
            'messages' => new List<Object>{ new Map<String, Object>{ 'role' => 'user', 'content' => content } },
            'output_config' => new Map<String, Object>{
                'format' => new Map<String, Object>{
                    'type' => 'json_schema',
                    'schema' => JSON.deserializeUntyped(request.jsonSchema)
                }
            }
        };
    }

    private LlmResponse parseResponse(String body, Long latencyMs) {
        MessageResponse message = (MessageResponse) JSON.deserialize(body, MessageResponse.class);
        if (message.stop_reason == 'refusal') {
            throw new LlmException('Claude declined to process this document.', false);
        }
        if (message.stop_reason == 'max_tokens') {
            throw new LlmException('The answer was cut off. Raise Max_Tokens__c for this document type.', false);
        }

        LlmResponse response = new LlmResponse();
        response.json = firstText(message.content);
        response.model = message.model;
        response.stopReason = message.stop_reason;
        response.inputTokens = message.usage?.input_tokens;
        response.outputTokens = message.usage?.output_tokens;
        response.latencyMs = latencyMs;
        return response;
    }

    private String firstText(List<ContentBlock> blocks) {
        if (blocks != null) {
            for (ContentBlock block : blocks) {
                if (block.type == 'text') {
                    return block.text;
                }
            }
        }
        throw new LlmException('Claude returned no text content.', false);
    }

    private String readErrorMessage(String body) {
        try {
            ErrorResponse error = (ErrorResponse) JSON.deserialize(body, ErrorResponse.class);
            return error.error?.message;
        } catch (JSONException e) {
            return body?.left(255);
        }
    }

    // Typed shapes of the API response. Fields we do not declare are ignored.
    private class MessageResponse {
        public String model;
        public String stop_reason;
        public List<ContentBlock> content;
        public Usage usage;
    }

    private class ContentBlock {
        public String type;
        public String text;
    }

    private class Usage {
        public Integer input_tokens;
        public Integer output_tokens;
    }

    private class ErrorResponse {
        public ErrorDetail error;
    }

    private class ErrorDetail {
        public String type;
        public String message;
    }
}
