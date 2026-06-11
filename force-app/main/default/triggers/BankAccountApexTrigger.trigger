trigger BankAccountApexTrigger on Bank_Account__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
	if(Trigger.isBefore){
            if(Trigger.isDelete){
                TriggerHelper.prevDelOfBankAcc(Trigger.old); //5thQ
            }
        }
        else if(Trigger.isAfter){
            if(Trigger.isInsert){
                TriggerHelper.totalBankAccounts(Trigger.new); //4thQ
            }
            else if(Trigger.isUpdate){
                
            }
            else if(Trigger.isDelete){
                
            }
        }
}