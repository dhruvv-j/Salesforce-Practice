trigger CaseApexTrigger on Case (before insert, after Insert) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            //TriggerHelper.preventCaseCreation(Trigger.new);
            
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            
            GitHubHelper.sendCaseForIssue(Trigger.new);
        }
    }
}