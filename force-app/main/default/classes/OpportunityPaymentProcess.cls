global class OpportunityPaymentProcess implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
	global List<Id> gidList;
    global Map<Id, String> oppPaymentLinkMap = new Map<Id, String>();
    global OpportunityPaymentProcess(List<Id> idList){
        System.debug(idList);
        gidList = idList;
        System.debug(gidList);
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){

        Database.QueryLocator qry = Database.getQueryLocator([
            SELECT Id, Name, Amount, Email__c
            FROM Opportunity
            WHERE Id IN :gidList
            AND Id IN (SELECT OpportunityId FROM OpportunityLineItem)
        ]);

    	System.debug('QueryLocator created: ' + qry);

    	return qry; 
}
    
    global void execute(Database.BatchableContext bc, List<Opportunity> scope){
        System.debug(scope);
        for(Opportunity opp: scope){
            String paymentLink = sendPaymentLinkToCustomer.generatePaymentLink(opp);
            if(paymentLink != null){
                oppPaymentLinkMap.put(opp.Id, paymentLink);
            }
        }
        System.debug(oppPaymentLinkMap);
    }
    
    global void finish(Database.BatchableContext bc){
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
        List<Opportunity> oppList = [Select Id, Name, Email__c
                                    FROM Opportunity
                                    Where Id in :oppPaymentLinkMap.keySet()];
        System.debug(oppList);
        for(Opportunity opp: oppList){
            String link = oppPaymentLinkMap.get(opp.Id);
            if(link != null && opp.Email__c != null){
                System.debug(opp.Email__c);
                System.debug(link);
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(new String[]{opp.Email__c});
                mail.setSubject('Payment Link for '+opp.Name);
                mail.setPlainTextBody('Please Complete your Payment here: '+ link);
                
                emailList.add(mail);
            }
        }
        if(!emailList.isEmpty()){
            Messaging.sendEmail(emailList);
        }   
        System.debug('Email sent Successfully');
        System.debug(emailList);
    }
}