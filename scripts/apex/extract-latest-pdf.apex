// Sends the newest PDF in Files to Claude and prints the extracted JSON. 
// SOQL is fine in a throwaway script; production code uses Selectors. 
Intake_Document_Type__mdt config = [ 
SELECT Prompt__c, Json_Schema__c, Model__c, Max_Tokens__c 
FROM Intake_Document_Type__mdt 
WHERE DeveloperName = 'Purchase_Order' 
]; 
ContentVersion file = [ 
SELECT Title, VersionData 
FROM ContentVersion 
WHERE FileExtension = 'pdf' AND IsLatest = TRUE 
ORDER BY CreatedDate DESC 
LIMIT 1 
]; 
LlmRequest request = new LlmRequest(); 
request.model = config.Model__c; 
request.systemPrompt = config.Prompt__c; 
request.userMessage = 'Extract the data from the attached document. Use null for anything that is not in it.'; 
request.pdfBase64 = EncodingUtil.base64Encode(file.VersionData); 
request.jsonSchema = config.Json_Schema__c; 
request.maxTokens = config.Max_Tokens__c.intValue(); 
LlmResponse response = new AnthropicProvider().extract(request); 
System.debug(file.Title + ' -> ' + response.json); 
System.debug( 
'Tokens in/out: ' + response.inputTokens + '/' + response.outputTokens + 
' in ' + response.latencyMs + ' ms' 
);