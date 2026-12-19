public interface IAccountsSelector extends fflib_ISObjectSelector {
    List<Account> selectByTaxIds(Set<String> taxIds);
}
