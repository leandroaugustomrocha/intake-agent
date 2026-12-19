/**
 * Central factory for the fflib layers. Every new Selector, Domain, Service
 * and SObject type is registered here.
 */
public inherited sharing class Application {
    // Order matters: parents before children.
    public static final fflib_Application.UnitOfWorkFactory UnitOfWork = new fflib_Application.UnitOfWorkFactory(
        new List<SObjectType>{
            Order.SObjectType,
            OrderItem.SObjectType,
            Intake_Request__c.SObjectType,
            ContentDocumentLink.SObjectType,
            Intake_Status__e.SObjectType
        }
    );
    public static final fflib_Application.ServiceFactory Service = new fflib_Application.ServiceFactory(
        new Map<Type, Type>{ ILlmProvider.class => AnthropicProvider.class }
    );
    public static final fflib_Application.SelectorFactory Selector = new fflib_Application.SelectorFactory(
        new Map<SObjectType, Type>{
            Intake_Request__c.SObjectType => IntakeRequestsSelector.class,
            Intake_Document_Type__mdt.SObjectType => IntakeDocumentTypesSelector.class,
            Llm_Model__mdt.SObjectType => LlmModelsSelector.class,
            ContentVersion.SObjectType => ContentVersionsSelector.class,
            Account.SObjectType => AccountsSelector.class,
            PricebookEntry.SObjectType => PricebookEntriesSelector.class,
            Pricebook2.SObjectType => PricebooksSelector.class
        }
    );
    public static final fflib_Application.DomainFactory Domain = new fflib_Application.DomainFactory(
        Application.Selector,
        new Map<SObjectType, Type>{ Intake_Request__c.SObjectType => IntakeRequests.Constructor.class }
    );
}
