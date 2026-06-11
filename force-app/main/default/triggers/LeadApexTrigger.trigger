trigger LeadApexTrigger on Lead (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    if(Trigger.isBefore){
            if(Trigger.isDelete){
                
            }
        }
        else if(Trigger.isAfter){
            if(Trigger.isInsert){
                TriggerHelper.cL(Trigger.new); //3rdQ
               
            }
            else if(Trigger.isUpdate){
                
            }
            else if(Trigger.isDelete){
                
            }
        }
}