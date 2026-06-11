public with sharing class OpportunityControllers {

    @AuraEnabled(cacheable=true)
    public static Map<String, List<Opportunity>> getOpportunitiesByStage() {
        Map<String, List<Opportunity>> stageMap = new Map<String, List<Opportunity>>();

        for (Opportunity opp : [
            SELECT Id, Name, Amount, StageName
            FROM Opportunity
            ORDER BY Amount DESC
        ]) {
            if (!stageMap.containsKey(opp.StageName)) {
                stageMap.put(opp.StageName, new List<Opportunity>());
            }
            if (stageMap.get(opp.StageName).size() < 5) {
                stageMap.get(opp.StageName).add(opp);
            }
        }
        return stageMap;
    }

    @AuraEnabled
    public static void deleteOpp(Id oppId) {
        delete [SELECT Id FROM Opportunity WHERE Id = :oppId];
    }
}