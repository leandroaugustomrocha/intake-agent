public inherited sharing class ContentVersionsSelector extends fflib_SObjectSelector implements IContentVersionsSelector {
    public static IContentVersionsSelector newInstance() {
        return (IContentVersionsSelector) Application.Selector.newInstance(ContentVersion.SObjectType);
    }
    public ContentVersionsSelector() {
        super(false, DataAccess.USER_MODE);
    }
    // VersionData (the file bytes) is left out on purpose: it is only loaded when needed.
    public override List<Schema.SObjectField> getSObjectFieldList() {
        return new List<Schema.SObjectField>{
            ContentVersion.Id,
            ContentVersion.ContentDocumentId,
            ContentVersion.Title,
            ContentVersion.FileExtension,
            ContentVersion.ContentSize
        };
    }
    public override Schema.SObjectType getSObjectType() {
        return ContentVersion.SObjectType;
    }
    public List<ContentVersion> selectLatestByContentDocumentIds(Set<Id> contentDocumentIds) {
        return (List<ContentVersion>) Database.query(
            newQueryFactory().setCondition('ContentDocumentId IN :contentDocumentIds AND IsLatest = true').toSOQL()
        );
    }
    public List<ContentVersion> selectWithDataById(Set<Id> ids) {
        return (List<ContentVersion>) Database.query(
            newQueryFactory().selectField(ContentVersion.VersionData).setCondition('Id IN :ids').toSOQL()
        );
    }
}
