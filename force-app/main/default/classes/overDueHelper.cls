public class overDueHelper {
    //triggerd from OppApexTrigger after Update
    public static void updateTotalOverDue(Map<Id, Opportunity> oppOldMap ,Map<Id, Opportunity> oppNewMap){
        List<Id> accIds = new List<Id>();
        List<Account> accToUpdate = new List<Account>();
        

        //use this function if update happened in OverDue__c checkbox or opp was closed
        for(Id i: oppOldMap.keySet()){
            Opportunity old = oppOldMap.get(i);
            Opportunity neww = oppNewMap.get(i); 
            if(old.OverDue__c != neww.OverDue__c || (old.StageName != neww.StageName && (neww.StageName == 'Closed Won' || neww.StageName == 'Closed Lost'))){
                accIds.add(neww.AccountId);
            }
        }

        List<Account> accs = [Select Id, Total_Number_of_Closed_Opportunity__c, Total_Number_of_Overdue_Opportunity__c, (Select Id, OverDue__c, OverDue_Days__c,StageName from Opportunities) from Account Where Id in :accIds];

        for(Account a: accs){
            Integer closed = 0;
            Integer overdue = 0;
            for(Opportunity o: a.Opportunities){
                if(o.OverDue__c == true && (o.StageName != 'Closed Won' && o.StageName != 'Closed Lost')){
                    overdue++;
                }
                if(o.StageName == 'Closed Won' || o.StageName == 'Closed Lost'){
                    closed++;
                }
            }
            a.Total_Number_of_Closed_Opportunity__c = closed;
            a.Total_Number_of_Overdue_Opportunity__c = overdue;
            accToUpdate.add(a);
        }
        Database.update(accToUpdate);
    }
}