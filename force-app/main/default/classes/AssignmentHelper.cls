public class AssignmentHelper {
    public static void preventAccountDel(Map<Id, Account> acc){
        List<Account> accList = [Select Id, (Select Id, Amount, StageName from Opportunities)
                                from Account 
                                Where Id in :acc.keySet()];
        for(Account a : accList){
            Integer Sum = 0;
            for(Opportunity o: a.Opportunities){
                if(o.StageName == 'Closed Lost'){
                    sum += (Integer)(o.Amount);
                }
            }
            if(sum > 100000){
                acc.get(a.Id).addError('Account cannot be Deleted');
            }
            sum = 0;
        }
    }
    public static void createOpp(Map<Id, Contact> con){
        List<Contact> cons = [Select Id, AccountId from Contact Where Id in :con.keySet() and AccountId != null];
        List<Id> accIdOfCon = new List<Id>();
        for(Contact c: cons){
            accIdOfCon.add(c.AccountId);
        }
        List<AggregateResult> agr = [Select Count(Id), AccountId from Contact
                                    Where AccountId in :accIdOfCon and AccountId != null Group by AccountId];
        System.debug(agr);
        List<Id> accId = new List<Id>();
        for(AggregateResult ag: agr){
            if(ag.get('expr0') == 3){
                Opportunity op = new Opportunity(Name='New', CloseDate = System.today(), StageName = 'Prospecting', AccountId=(Id)ag.get('AccountId'));
                Database.insert(op, false);
                Account a = new Account(Id=(Id)ag.get('AccountId'), OpportunityId__c=op.Id);
                Database.upsert(a, false);
            }
            if(ag.get('expr0') == 5){
                accId.add((Id)ag.get('AccountId'));
            }
        }
        List<Account> accFor5 = [Select Id, OpportunityId__c from Account
                                Where Id in :accId];
        List<Id> oppId5 = new List<Id>();
        for(Account a: accFor5){
            oppId5.add(a.OpportunityId__c);
        }
        List<Opportunity> opp = [Select Id, StageName from Opportunity Where Id in :oppId5];
        for(Opportunity o: opp){
            o.StageName = 'Closed Won';
        }
        Database.update(opp, false);
    }
}