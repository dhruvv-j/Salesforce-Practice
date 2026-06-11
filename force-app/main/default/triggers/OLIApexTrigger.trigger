trigger OLIApexTrigger on OpportunityLineItem (before insert) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            TriggerHelper.checkUnitPrice(Trigger.new);
        }
    }
}