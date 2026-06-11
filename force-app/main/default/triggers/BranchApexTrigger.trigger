trigger BranchApexTrigger on Branch__c (after update) {
    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            Map<Id, Branch__c> oldVal = Trigger.oldMap;
            Map<Id, Branch__c> newval = Trigger.newMap;
            List<Branch__c> br = new List<Branch__c>();
            for(Id b: newVal.keySet()){
                if(newVal.get(b).isActive__c == 'Inactive' && oldVal.get(b).isActive__c != newVal.get(b).isActive__c){
                    br.add(newVal.get(b));
                }
            }
            
            if(!br.isEmpty()){
                TriggerHelper.deactivateBranchAndAccount(br);
            }
        }
    }
}