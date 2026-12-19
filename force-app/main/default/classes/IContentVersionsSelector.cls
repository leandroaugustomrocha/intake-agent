public interface IContentVersionsSelector extends fflib_ISObjectSelector {
    List<ContentVersion> selectLatestByContentDocumentIds(Set<Id> contentDocumentIds);
    List<ContentVersion> selectWithDataById(Set<Id> ids);
}
