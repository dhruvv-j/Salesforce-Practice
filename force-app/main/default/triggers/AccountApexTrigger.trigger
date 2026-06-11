trigger AccountApexTrigger on Account (before insert, after insert, after update,after delete, before delete) {
    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            //LogisticsHelper.sendUpdateEmail(Trigger.new ,Trigger.oldMap, Trigger.newMap);
        }
        if(Trigger.isInsert){
            //System.debug('Create Contact Trigger was called');
            
            //LogisticsHelper.createContact(Trigger.new);
        }
        if(Trigger.isDelete){
            //TriggerHelper.mergeBackup(Trigger.old);
        }
    }
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            //LogisticsHelper.ensureNoOfContact(Trigger.new);
        }
        if(Trigger.isDelete){
            //AssignmentHelper.preventAccountDel(Trigger.oldMap);
        }
    }
}