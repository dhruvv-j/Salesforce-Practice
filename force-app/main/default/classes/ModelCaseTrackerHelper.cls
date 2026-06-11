public class ModelCaseTrackerHelper {
    public static void countCases(List<Model_Case__c> mCases){
        Set<Id> setOfModelId = new Set<Id>();
        for(Model_Case__c mC: mCases){
            if(mC.Tracker_Model__c != null){
                setOfModelId.add(mC.Tracker_Model__c);
            }
        }
        List<AggregateResult> agrResult = [Select Tracker_Model__c,Count(Id)countOfCases from Model_Case__c WHERE Tracker_Model__c In :setOfModelId group by Tracker_Model__c];

        List<Tracker_Model__c> tmToUpdate = new List<Tracker_Model__c>();
        
        for(AggregateResult ag : AgrResult ){
            tmToUpdate.add(new Tracker_Model__c(Id = (Id)ag.get('Tracker_Model__c'), Total_No_Of_Cases__c = (Integer)ag.get('countOfCases')));
        }
        
        if(tmToUpdate.size() > 0 ){
            update tmToUpdate; 
        }
                
    }
    public static void resolveCase(Map<Id, Model_Case__c> mCases){
        List<Model_Case__c> caseToUpdate = [Select Id, Resolution_Details__c, Status__c from Model_Case__c Where Id in :mCases.keySet()];
        for(Model_Case__c c: caseToUpdate){
            if(c.Resolution_Details__c != null && c.Resolution_Details__c != ''){
                c.Status__c = 'Resolved';
            }
        }
        update caseToUpdate;
    }
    public static void requireResolution(List<Model_Case__c> oldCases, List<Model_Case__c> newCases){
        System.debug('Enter');
        System.debug(oldCases.size());
        for(Integer i = 0; i<oldCases.size();i++){
            System.debug('Iteration '+i);
            System.debug(oldCases.get(i).Resolution_Details__c +'+'+newCases.get(i).Resolution_Details__c +' + '+oldCases.get(i).Status__c+' + '+newCases.get(i).Status__c);
            if(oldCases.get(i).Resolution_Details__c == null && newCases.get(i).Resolution_Details__c == null){
                System.debug('True 1');
                if(oldCases.get(i).Status__c != newCases.get(i).Status__c){
                    System.debug('True 2');
                    newCases.get(i).addError('Fill Resolution Details');
                }
            }
        }
    }
}