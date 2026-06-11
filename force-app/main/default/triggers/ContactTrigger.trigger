trigger ContactTrigger on Contact (after insert, after update) {
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            // LogisticsHelper.insertContact(Trigger.new);
           // AssignmentHelper.createOpp(Trigger.newMap);
           //HubSpotHelper.createConOnHubSpot(Trigger.new);
        }
        if(Trigger.isUpdate){
            // LogisticsHelper.updateContact(Trigger.old,Trigger.new, Trigger.oldMap, Trigger.newMap);
            //HubSpotHelper.updateConOnHubSpot(Trigger.newMap, Trigger.oldMap);
        }   
    }
}