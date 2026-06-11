trigger PropertyTrigger on Property_Detail__c (after insert, before update) {
    
    if(Trigger.isBefore){
        if(Trigger.isUpdate){
            //PropertyTriggerHelper.updadteFarmerId(trigger.oldMap, Trigger.newMap);
            //PropertyTriggerHelper.preventNewFarmer(trigger.oldMap, Trigger.newMap);
        }
    }

}