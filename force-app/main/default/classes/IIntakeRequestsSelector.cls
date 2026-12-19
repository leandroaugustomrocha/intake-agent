public interface IIntakeRequestsSelector extends fflib_ISObjectSelector {
    List<Intake_Request__c> selectById(Set<Id> ids);
}
