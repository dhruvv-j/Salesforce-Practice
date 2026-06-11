public class LogisticsHelper {
    public static void ensureNoOfContact(List<Account> acc){
        for(Account a: acc){
            if(a.No_of_Contact__c <= 0){
                a.addError('Number of Contact must be +ve');
            }
        }
    }


    public static void createContact(List<Account> acc){
        System.debug('Create Contact was Called');
        User curr = [Select Id, Profile.Name from User Where Id = :UserInfo.getUserId() LIMIT 1];
        List<Contact> conList = new List<Contact>();
        System.debug('User hu mai = '+curr);
        System.debug('PN - '+curr.Profile.Name);
        if(curr.Profile.Name == 'Account Executive'){
            
            for(Account a: acc){
                System.debug('Inside If for acc '+a.Name);
                for(Integer i = 1; i<=a.No_of_Contact__c; i++){
                    Contact c = new Contact(LastName=a.Name+'Contact '+i, AccountId=a.Id);
                    conList.add(c);
                }
            }
        }
        System.debug(conList);
        if(conList.size() > 0){
            try {
                Database.insert(conList);
            } catch (Exception e) {
                System.debug(e.getMessage());
            }
        }
        countContact(acc);
        
    }

    public static void countContact(List<Account> acc){
        List<Account> accCon = [Select Id, (Select Id from Contacts) FROM Account Where Id in :acc];
        List<Account> accToUpdate = new List<Account>();

        for(Account a: accCon){
            System.debug('Size of Con '+a.Contacts.size());
            a.Total_Number_of_Contact__c = a.Contacts.size();
            System.debug('Ye hai Upd Acc '+ a);
            accToUpdate.add(a);
        }

        try {
            Database.update(accToUpdate);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }

    public static void updateContact(List<Contact> conOld,List<Contact> con, Map<Id,Contact> befCon, Map<Id, Contact> afCon){
        Set<Id> idOfOldAcc = new Set<Id>();
        Set<Id> idOfNewAcc = new Set<Id>();

        for(Contact c: conOld){
            idOfOldAcc.add(c.AccountId);
        }
        for(Contact c: con){
            idOfNewAcc.add(c.AccountId);
        }


        Map<Id, Account> accOld = new Map<Id, Account>([Select Id, Total_Number_of_Contact__c from Account where Id in :idOfOldAcc]);
        Map<Id, Account> accNew = new Map<Id, Account>([Select Id, Total_Number_of_Contact__c from Account where Id in :idOfNewAcc]);

        List<Account>  accToUpdate =  new List<Account>();
        for(Contact c: con){
            if(befCon.get(c.Id).AccountId != afCon.get(c.Id).AccountId){
                Account old = accOld.get(befCon.get(c.Id).AccountId);
                Account nw = accNew.get(afCon.get(c.Id).AccountId);
                
                nw.Total_Number_of_Contact__c += 1;
                old.Total_Number_of_Contact__c -= 1;
                System.debug('Ye New Acc '+ nw);
                System.debug('Ye Old Acc '+ old);
                
                accToUpdate.add(nw);
                accToUpdate.add(old);
            }
        }

        try {
            Database.update(accToUpdate);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }
    
    public static void insertContact(List<Contact> con){
        Set<Id> idOfAcc = new Set<Id>();

        for(Contact c: con){
            idOfAcc.add(c.AccountId);
        }


        Map<Id, Account> acc = new Map<Id, Account>([Select Id, Total_Number_of_Contact__c from Account where Id in :idOfAcc]);
        List<Account>  accToUpdate =  new List<Account>();
        for(Contact c: con){
            Account a = acc.get(c.AccountId);
            System.debug('Ye Original Acc '+ a);
            a.Total_Number_of_Contact__c += 1;
            System.debug('Ye Incremented Acc '+ a);
            accToUpdate.add(a);
        }

        try {
            Database.update(accToUpdate);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }

    public static void sendUpdateEmail(List<Account> acc, Map<Id, Account> oldAcc, Map<Id, Account> newAcc){
        List<Account> accList = [Select Id, Total_Number_of_Contact__c, No_of_Contact__c, Email__c,(Select Id from Contacts) from Account Where Id in :acc];

        EmailTemplate et = [Select Id from EmailTemplate Where DeveloperName = 'LogisticPro_Alert_Template'];
        System.debug('email - temp '+et);
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for(Account a: accList){
            Contact c = a.Contacts.get(0);
            if(oldAcc.get(a.Id).Total_Number_of_Contact__c != newAcc.get(a.Id).Total_Number_of_Contact__c || oldAcc.get(a.Id).No_of_Contact__c != newAcc.get(a.Id).No_of_Contact__c){
                System.debug('Values Change hui hai');

                if(a.Total_Number_of_Contact__c != a.No_of_Contact__c){
                    System.debug('Values Equal nahi hai');
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setTemplateId(et.Id);
                    email.setToAddresses(new String[]{a.Email__c});
                    email.setTargetObjectId(c.Id);
                    email.setWhatId(a.Id);
                    email.setTreatTargetObjectAsRecipient(false);

                    //debug
                    System.debug('Debugs hai Ye');
                    System.debug(email.getTemplateId());
                    System.debug(email.getToAddresses());

                    
                    emails.add(email);
                }
            }
        }

        Messaging.SendEmailResult[] results = Messaging.sendEmail(emails);
        for (Messaging.SendEmailResult res : results) {
            if (res.isSuccess()) {
                System.debug('Email sent successfully');
            }
            else {
                System.debug('The following errors occurred: ' + res.getErrors());                 
            }
        }
        
    }
}