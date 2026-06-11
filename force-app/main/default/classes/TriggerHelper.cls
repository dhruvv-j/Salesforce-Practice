public class TriggerHelper {
    public static void oppCreate(Map<Id, Account> acc){
        List<Account> accWithZeroOpp = [Select Id,Name from Account 
                                        Where Id Not In (Select AccountId from Opportunity)];
        List<Account> accOppCreate = new List<Account>();
        
        for(Account a: accWithZeroOpp){
            if(acc.containsKey(a.Id)){
                accOppCreate.add(a);
            }
        }
        
        List<Opportunity> oppToInsert = new List<Opportunity>();
        
        for(Account a: accOppCreate){
            Opportunity o = new Opportunity(Name='First Opportunity-'+a.Name, 
                                                StageName = 'Negotiation/Review Stage', 
                                                Closedate = Date.today(), 
                                                accountId = a.Id);
            oppToInsert.add(o);
            
        }
        Database.insert(oppToInsert,false);
    }
    public static void preventDeletion(Map<Id, Account> acc){
        List<Account> accWithProsOpp = [Select Id,Name from Account 
                                        Where Id In (Select AccountId from Opportunity Where StageName = 'Prospecting')];
        //,(Select Id, StageName from Opportunities)
        //List<Account> prevAcc = new List<Account>();
        for(Account a: accWithProsOpp){
            if(acc.containsKey(a.Id)){
                //prevAcc.add(a);
                acc.get(a.Id).addError('Cannot delete this Account because has open Opportunities related to it');
			}
         }
    }
    public static void cL(List<Lead> ld){
        List<Lead> allLeads= [Select Id from Lead Where isConverted = false AND LeadSource = 'Phone Inquiry' AND ID in :ld];
        
        for(Lead l: allLeads){
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(l.id);
            lc.convertedStatus = 'Closed - Converted';
            Database.LeadConvertResult lcr = Database.convertLead(lc);
		}
    }
    public static void totalBankAccounts(List<Bank_Account__c> ba){
        
        Set<Id> bankIds = new Set<Id>();
        Set<Id> branchIds = new Set<Id>();
        
        for(Bank_Account__c acc : ba){
            branchIds.add(acc.Branch__c);
        }
        
        Map<Id, Branch__c> branchMap = new Map<Id, Branch__c>(
        [SELECT Id, Bank__c FROM Branch__c WHERE Id IN :branchIds]
    	);
        
        for(Branch__c br: branchMap.values()){
            bankIds.add(br.Bank__c);
        }
        
        List<AggregateResult> results = [SELECT Branch__r.Bank__c bankId, COUNT(Id) totalAccounts
                                         FROM Bank_Account__c
                                         WHERE Branch__r.Bank__c IN :bankIds
                                         GROUP BY Branch__r.Bank__c
                                    	];
        
        Map<Id, Integer> bankAccountCount = new Map<Id, Integer>();
        for(AggregateResult ar : results){
            bankAccountCount.put(
                (Id) ar.get('bankId'),
                (Integer) ar.get('totalAccounts')
            );
        }
       
        List<Bank__c> banksToUpdate = new List<Bank__c>();
        for(Id bankId : bankIds){
            Bank__c bank = new Bank__c(
                Id = bankId,
                TotalBankAccounts__c = bankAccountCount.containsKey(bankId) 
                                       ? bankAccountCount.get(bankId) 
                                       : 0
            );
            banksToUpdate.add(bank);
        }
                
        Database.update(banksToUpdate,false);
    }
    public static void prevDelOfBankAcc(List<Bank_Account__c> ba){
        List<Bank_Account__c> acc = [Select Id, (Select Id from Transactions__r) from Bank_Account__c Where Id In :ba];
        for(Bank_Account__c b: acc){
            if(b.Transactions__r.size()>0){
                b.addError('Bank Account has Transactions, Cant be Deleted');
            }
        }
    }
    public static void deactivateBranchAndAccount(List<Branch__c> br){
        List<Bank_Account__c> ba = [Select Id from Bank_Account__c where Branch__c IN :br];
        for(Bank_Account__c b: ba){
            b.isActive__c = 'Inactive';
        }
        Database.update(ba, false);
    }
    public static void preventCaseCreation(List<Case> newList) {
        Set<Id> ownerIds = new Set<Id>();
        for (Case c : newList) {
            ownerIds.add(c.OwnerId);
        }

        Map<Id, Integer> ownerCaseCountMap = new Map<Id, Integer>();
        
        List<AggregateResult> aggRes = [SELECT OwnerId, COUNT(Id) caseCount 
                                   FROM Case 
                                   WHERE IsClosed = false AND OwnerId IN :ownerIds 
                                   GROUP BY OwnerId];
        
        for (AggregateResult ar : aggRes) {
            ownerCaseCountMap.put((Id)ar.get('OwnerId'), (Integer)ar.get('caseCount'));
        }

        for (Case c : newList) {
            Integer existingCount = ownerCaseCountMap.get(c.OwnerId);
            
            if (existingCount != null && existingCount >= 2) {
                c.addError('You cannot create this Case. You already have more than 2 open cases');
            }
        }
    }
    public static void duplicateOpp(List<Opportunity> newList) {
        Set<String> names = new Set<String>();
        Set<Id> accountIds = new Set<Id>();

        for (Opportunity opp : newList) {
            if (opp.Name != null && opp.AccountId != null) {
                names.add(opp.Name);
                accountIds.add(opp.AccountId);
            }
        }

        if (names.isEmpty()) return;

        Set<String> existingRecordsMap = new Set<String>();
        for (Opportunity existingOpp : [SELECT Name, AccountId 
                                        FROM Opportunity 
                                        WHERE Name IN :names AND AccountId IN :accountIds]) {
            existingRecordsMap.add(existingOpp.Name + existingOpp.AccountId);
        }

        for (Opportunity opp : newList) {
            String identifier = opp.Name + opp.AccountId;
            if (existingRecordsMap.contains(identifier)) {
                opp.Name = opp.Name + ' Duplicate Opportunity';
            }
        }
    }
    public static void updateAvgTrans(Map<Id, Transaction__c> trans){
			List<Transaction__c> triList = [select Bank_Account__r.Branch__r.Bank__c from Transaction__c 
                                            where Id IN :trans.keySet()];
			Set<Id> bank_ids = new Set<Id>();
			for(Transaction__c t: triList){
				bank_ids.add(t.Bank_Account__r.Branch__r.Bank__c);
			}
			List<AggregateResult> ar = [SELECT Bank_Account__r.Branch__r.Bank__c bankId, AVG(Deposit_Amount__c) avg
                                        FROM Transaction__c WHERE Bank_Account__r.Branch__r.Bank__c IN :bank_ids
										GROUP BY Bank_Account__r.Branch__r.Bank__c];

  			List<Bank__c> bankList = new List<Bank__c>();

  			for(AggregateResult agr : ar){
                Id bankId = (Id)agr.get('bankId');
                Decimal avg = (Decimal)agr.get('avg');
                Bank__c bank = new Bank__c(Id = bankId, Average_Transaction_Amount__c = avg);
                bankList.add(bank);
            }
        update bankList;
    }
    public static void mergeBackup(List<Account> accList){
		List<Account_Backup__c> backupList = new List<Account_Backup__c>();
        for(Account a: accList){
            if(a.MasterRecordId != null){
                Account_Backup__c ba = new Account_Backup__c();
                ba.Name = a.Name;
                ba.Phone__c = a.Phone;
                backupList.add(ba);
            }
        }

        if(!backupList.isEmpty()){
            insert backupList;
        }
    }
    public static void restriction(List<Opportunity> curr, Map<Id, Opportunity> oMap) {
        Set<Id> oppIds = new Set<Id>();
        for(Opportunity opp : curr){
            if(opp.StageName != oMap.get(opp.Id).StageName){
                oppIds.add(opp.Id);
            }
        }
        if(!oppIds.isEmpty()){
            Set<Id> oppWithTask = new Set<Id>();
            for(Task t : [SELECT WhatId FROM Task WHERE WhatId IN :oppIds]){
                oppWithTask.add(t.WhatId);
            }
            for(Opportunity opp : curr){
                if(oppIds.contains(opp.Id) && !oppWithTask.contains(opp.Id)){
                    opp.addError('You can\'t change the stage until any task is related to it');
                }
            }
        }
    }
    public static void  checkUnitPrice(List<OpportunityLineItem> opLit) {
        System.debug('checkUnitPrice Fun Entry with List of OLI '+opLit);
        Set<Id> pricebookEntryIds = new Set<Id>();
        for(OpportunityLineItem oli : opLit){
            pricebookEntryIds.add(oli.PricebookEntryId);
        }
        Map<Id, PricebookEntry> pbeMap = new Map<Id, PricebookEntry>([SELECT Id, UnitPrice, Product2.Description FROM PricebookEntry 
                                                                      WHERE Id IN :pricebookEntryIds]);
        for(OpportunityLineItem oli : opLit){
            PricebookEntry pbe = pbeMap.get(oli.PricebookEntryId);
            if(pbe.UnitPrice <= 1000){
                oli.addError('Product Price should be greater than INR 1000');
            }
            else{
                oli.Description = pbe.Product2.Description;
            }
        }
        System.debug('checkUnitPrice Fun Exit');
    }
    public static void opportunityInsertPayment(Map<Id, Opportunity> nmap, Map<Id, Opportunity> oMap){
        System.debug('opportunityInsertPayment Fun Entry with NewMap of Opp '+nmap);
        List<Id> opList = new List<Id>();
        for(Id i : nmap.keySet()){

            Opportunity op = nmap.get(i);
            Opportunity oldOp = oMap.get(i);

            if(op.StageName == 'Closed Won' &&
               oldOp.StageName != 'Closed Won'){

                opList.add(op.Id);
            }
        }

        if(!opList.isEmpty()){
            OpportunityPaymentProcess myObj = new OpportunityPaymentProcess(opList);
            Database.executeBatch(myObj,1);
        }
        System.debug('opportunityInsertPayment Fun Exit');
    }
}