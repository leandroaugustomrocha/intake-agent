@IsTest
private class AnthropicProviderTest {
    private class ClaudeMock implements HttpCalloutMock {
        private final Integer statusCode;
        private final String body;
        public HttpRequest lastRequest;

        public ClaudeMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HttpResponse respond(HttpRequest request) {
            lastRequest = request;
            HttpResponse response = new HttpResponse();
            response.setStatusCode(statusCode);
            response.setHeader('Content-Type', 'application/json');
            response.setBody(body);
            return response;
        }
    }

    private static LlmRequest sampleRequest() {
        LlmRequest request = new LlmRequest();
        request.model = 'claude-haiku-5-5';
        request.systemPrompt = 'You read purchase orders.';
        request.userMessage = 'Extract the data from the attached document.';
        request.pdfBase64 = EncodingUtil.base64Encode(Blob.valueOf('%PDF-1.4 fake'));
        request.jsonSchema = '{"type":"object","properties":{"poNumber":{"type":"string"}},"required":["poNumber"],"additionalProperties":false}';
        request.maxTokens = 1024;
        return request;
    }

    private static String successBody(String stopReason) {
        return ('{"model":"claude-haiku-5-5","stop_reason":"' +
        stopReason +
        '",' +
        '"content":[{"type":"text","text":"{\\"poNumber\\":\\"PO-1\\"}"}],' +
        '"usage":{"input_tokens":1200,"output_tokens":40}}');
    }

    @IsTest
    static void extract_successfulResponse_returnsJsonAndUsage() {
        ClaudeMock mock = new ClaudeMock(200, successBody('end_turn'));
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        LlmResponse response = new AnthropicProvider().extract(sampleRequest());
        Test.stopTest();

        Assert.areEqual('{"poNumber":"PO-1"}', response.json, 'Should return the text block');
        Assert.areEqual(1200, response.inputTokens, 'Should map input tokens');
        Assert.areEqual(40, response.outputTokens, 'Should map output tokens');
        Assert.areEqual('claude-haiku-5-5', response.model, 'Should map the model');
        Assert.areEqual(
            'callout:Anthropic_API/v1/messages',
            mock.lastRequest.getEndpoint(),
            'Should use the Named Credential'
        );
        Assert.areEqual('2023-06-01', mock.lastRequest.getHeader('anthropic-version'), 'Should send the API version');
    }

    @IsTest
    static void extract_requestBody_sendsPdfFirstAndJsonSchema() {
        ClaudeMock mock = new ClaudeMock(200, successBody('end_turn'));
        Test.setMock(HttpCalloutMock.class, mock);

        Test.startTest();
        new AnthropicProvider().extract(sampleRequest());
        Test.stopTest();

        Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(mock.lastRequest.getBody());
        Assert.areEqual('claude-haiku-5-5', body.get('model'), 'Should send the model');
        Map<String, Object> message = (Map<String, Object>) ((List<Object>) body.get('messages'))[0];
        List<Object> content = (List<Object>) message.get('content');
        Assert.areEqual('document', ((Map<String, Object>) content[0]).get('type'), 'PDF must come first');
        Assert.areEqual('text', ((Map<String, Object>) content[1]).get('type'), 'Instructions come after the PDF');
        Map<String, Object> outputConfig = (Map<String, Object>) body.get('output_config');
        Map<String, Object> format = (Map<String, Object>) outputConfig.get('format');
        Assert.areEqual('json_schema', format.get('type'), 'Should ask for structured output');
    }

    @IsTest
    static void extract_rateLimited_throwsRetryableException() {
        Test.setMock(
            HttpCalloutMock.class,
            new ClaudeMock(429, '{"type":"error","error":{"type":"rate_limit_error","message":"Slow down"}}')
        );
        try {
            new AnthropicProvider().extract(sampleRequest());
            Assert.fail('Expected an LlmException');
        } catch (LlmException e) {
            Assert.isTrue(e.isRetryable, 'HTTP 429 should be retryable');
            Assert.isTrue(e.getMessage().contains('Slow down'), 'Should show the API error message');
        }
    }

    @IsTest
    static void extract_badRequest_throwsNonRetryableException() {
        Test.setMock(
            HttpCalloutMock.class,
            new ClaudeMock(400, '{"type":"error","error":{"type":"invalid_request_error","message":"Bad schema"}}')
        );
        try {
            new AnthropicProvider().extract(sampleRequest());
            Assert.fail('Expected an LlmException');
        } catch (LlmException e) {
            Assert.isFalse(e.isRetryable, 'HTTP 400 should not be retried');
        }
    }

    @IsTest
    static void extract_refusal_throwsNonRetryableException() {
        Test.setMock(HttpCalloutMock.class, new ClaudeMock(200, successBody('refusal')));
        try {
            new AnthropicProvider().extract(sampleRequest());
            Assert.fail('Expected an LlmException');
        } catch (LlmException e) {
            Assert.isFalse(e.isRetryable, 'A refusal should not be retried');
        }
    }

    @IsTest
    static void extract_maxTokens_throwsNonRetryableException() {
        Test.setMock(HttpCalloutMock.class, new ClaudeMock(200, successBody('max_tokens')));
        try {
            new AnthropicProvider().extract(sampleRequest());
            Assert.fail('Expected an LlmException');
        } catch (LlmException e) {
            Assert.isTrue(e.getMessage().contains('Max_Tokens__c'), 'Should tell the admin what to change');
        }
    }
}
