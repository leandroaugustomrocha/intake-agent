public interface ILlmModelsSelector extends fflib_ISObjectSelector {
    List<Llm_Model__mdt> selectByModelIds(Set<String> modelIds);
}
