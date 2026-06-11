trigger OppApexTrigger on Opportunity (after update, before insert, before update){
    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            overDueHelper.updateTotalOverDue(Trigger.oldMap ,Trigger.newMap);
            //TriggerHelper.opportunityInsertPayment(Trigger.newMap, Trigger.oldMap);
        }
    }
    if(Trigger.isBefore){
        /*if(Trigger.isUpdate){
            TriggerHelper.restriction(Trigger.new, Trigger.oldMap);
        }*/
        if(Trigger.isInsert){ 
            //TriggerHelper.duplicateOpp(Trigger.new);
        }
    }
}