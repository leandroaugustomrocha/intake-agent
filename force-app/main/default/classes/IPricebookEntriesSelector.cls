public interface IPricebookEntriesSelector extends fflib_ISObjectSelector {
    List<PricebookEntry> selectActiveByProductCodes(Id pricebookId, Set<String> productCodes);
    List<PricebookEntry> selectActiveByProductIds(Id pricebookId, Set<Id> productIds);
}
