global class overDueBatchClass implements Database.Batchable<SObject>, Database.Stateful{
    //global final String Query;
    public Integer overdue = 0;
    public List<Opportunity> overdueOpp = new  List<Opportunity>();
    // global overDueBatchClass(String q){
    //     Query = q;
    //     overdue = 0;
    //     overdueOpp = new List<Opportunity>();
    // }

    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('Select Id, Name, CloseDate, StageName from Opportunity');
    }

    global void execute(Database.BatchableContext bc, List<Opportunity> scope){
        List<Opportunity> oppToUpdate = new List<Opportunity>();
        System.debug(scope.size());
        for(Opportunity o: scope){
            Date d = System.today();
            if(o.CloseDate < d && o.StageName != 'Closed Won' && o.StageName != 'Closed Lost'){
                System.debug(true); 
                o.OverDue__c = true;
                Integer diff = o.CloseDate.daysBetween(d);
                o.OverDue_Days__c = diff;
                overdue++;
                System.debug(overdue);
                overdueOpp.add(o);
                System.debug(overdueOpp);
                oppToUpdate.add(o);
            }
        }

        Database.update(oppToUpdate, false);
    }
    global void finish(Database.BatchableContext bc){
        System.debug(overdue);
        List<User> admins = [SELECT Id, Name, Email, Profile.Name, CreatedDate FROM User WHERE Profile.Name = 'System Administrator' AND UserType = 'Standard' AND IsActive = TRUE AND Profile.UserLicense.Name IN ('Salesforce')];

        String body = '';
        Integer i = 5;
        for(Opportunity o: overdueOpp){
            i--;
            body += 'Opp Name - '+o.Name+' StageName - '+o.StageName+' \n';
            if(i == 0){
                break;
            }
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(User u: admins){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{u.Email});
            mail.setSubject('Over Due Opp');
            mail.setPlainTextBody('Dear '+u.Name+'\n Total Overdue Opp = '+overdue+'\n '+body);
            emails.add(mail);
        }
        System.debug(emails);
        Messaging.sendEmail(emails);
        System.debug('Batch Processing Completed');
    }
}