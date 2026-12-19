/**
 * Creates the handler named in the document type configuration. Tests replace a handler with setMock(), the same idea as fflib factories.
 */
public inherited sharing class IntakeDocumentHandlers {
    private static Map<String, IIntakeDocumentHandler> mocksByClassName = new Map<String, IIntakeDocumentHandler>();
    public static IIntakeDocumentHandler newInstance(String className) {
        if (mocksByClassName.containsKey(className)) {
            return mocksByClassName.get(className);
        }
        Type handlerType = String.isBlank(className) ? null : Type.forName(className);
        if (handlerType == null) {
            throw new IntakeException('Handler class not found: ' + className);
        }
        Object handler = handlerType.newInstance();
        if (!(handler instanceof IIntakeDocumentHandler)) {
            throw new IntakeException(className + ' does not implement IIntakeDocumentHandler.');
        }
        return (IIntakeDocumentHandler) handler;
    }
    @TestVisible
    private static void setMock(String className, IIntakeDocumentHandler mock) {
        mocksByClassName.put(className, mock);
    }
}
