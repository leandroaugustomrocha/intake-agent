// Smoke test: one tiny call that proves the Named Credential works.
HttpRequest request = new HttpRequest();
request.setEndpoint('callout:Anthropic_API/v1/messages');
request.setMethod('POST');
request.setHeader('Content-Type', 'application/json');
request.setHeader('anthropic-version', '2023-06-01');
request.setBody(
JSON.serialize(new Map<String, Object>{
'model' => 'claude-haiku-5-5',
'max_tokens' => 20,
'messages' => new List<Object>{
new Map<String, Object>{ 'role' => 'user', 'content' => 'Answer with one word: pong' }
}
})
);
HttpResponse response = new Http().send(request);
System.debug(response.getStatusCode() + ' ' + response.getBody());