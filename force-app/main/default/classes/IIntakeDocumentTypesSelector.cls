public interface IIntakeDocumentTypesSelector extends fflib_ISObjectSelector {
    Intake_Document_Type__mdt selectActiveByDeveloperName(String developerName);
    List<Intake_Document_Type__mdt> selectAllActive();
}
