trigger ApexTrigger on Account (before insert,before update,before delete, after insert, after update, after delete) {
    if(Trigger.isBefore){
        if(Trigger.isDelete){
            TriggerHelper.preventDeletion(Trigger.oldMap);//2ndQ
        }
    }
    else if(Trigger.isAfter){
        if(Trigger.isInsert){
            TriggerHelper.oppCreate(Trigger.newMap);//1stQ
           
        }
        else if(Trigger.isUpdate){
            TriggerHelper.oppCreate(Trigger.newMap);//1stQ
        }
        else if(Trigger.isDelete){
            
        }
    }
}