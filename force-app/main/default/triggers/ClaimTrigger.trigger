trigger ClaimTrigger on Claim__c (before insert, after insert) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            PropertyTriggerHelper.claimCreation(Trigger.new);
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            PropertyTriggerHelper.claimEmail(Trigger.new);            
        }
    }
}