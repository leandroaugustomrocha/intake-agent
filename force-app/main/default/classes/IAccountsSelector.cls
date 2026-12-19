public interface IAccountsSelector extends fflib_ISObjectSelector {
    List<Account> selectByTaxIds(Set<String> taxIds);
    List<Account> selectById(Set<Id> ids);
}
