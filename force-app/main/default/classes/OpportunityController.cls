public with sharing class OpportunityController {
   @AuraEnabled(cacheable= true)
   public static List<Opportunity> getOpportunities(String name){     
       return [
           SELECT Id, Name, Type, StageName, Account.Name, CreatedDate, Amount
           FROM Opportunity
           WHERE StageName =:name 
       ];
   }
   @AuraEnabled(cacheable= true)
   public static List<Opportunity> getAllOpportunities(){     
       return [
           SELECT Id, Name, Type, StageName, Account.Name, CreatedDate, Amount
           FROM Opportunity 
       ];
   }
   @AuraEnabled(cacheable= true)
   public static List<Opportunity> getOpportunityByDate(Date d){
       return [
           SELECT Id, Name, Type, StageName, Account.Name, CreatedDate
           FROM Opportunity
           WHERE CreatedDate > :d 
       ];
   }
   
   @AuraEnabled
    public static void updateOpportunity(List<String> ids, String newStage){
        List<Opportunity> opp = new List<Opportunity>();
        for(String id : ids){
            Opportunity op = new Opportunity(Id = (Id)id, StageName = newStage);
            opp.add(op);
        }
        update opp;
   }
   @AuraEnabled
    public static void updateOpportunityStage(Id oppId, String newStage) {
        Opportunity opp = new Opportunity(
            Id = oppId,
            StageName = newStage
        );
        update opp;
    }
    @AuraEnabled
    public static void updateOpps(List<Opportunity> oppList) {
        if (oppList == null || oppList.isEmpty()) {
            return;
        }

        try {
            update oppList;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating opportunities: ' + e.getMessage());
        }
    }
}