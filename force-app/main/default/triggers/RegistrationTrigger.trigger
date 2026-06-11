trigger RegistrationTrigger on Registration__c (before insert, after insert, after update) {
    if(Trigger.isAfter && Trigger.isInsert){
        System.debug('after Insert Triggered');
        CyntexaHelper.decreaseAmount(Trigger.new);
    }
    if(Trigger.isBefore && Trigger.isInsert){
        System.debug('Before Insert triggered');
        CyntexaHelper.limitReached(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isUpdate){
        System.debug('After Update Triggered');
        CyntexaHelper.statusUpdate(Trigger.new, Trigger.oldMap);
    }
}