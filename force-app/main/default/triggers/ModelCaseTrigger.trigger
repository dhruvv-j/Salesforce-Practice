trigger ModelCaseTrigger on Model_Case__c (after insert, before Update) {
    if(Trigger.isBefore){
        if(Trigger.isUpdate){
            ModelCaseTrackerHelper.requireResolution(Trigger.old, Trigger.new);
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            ModelCaseTrackerHelper.countCases(Trigger.new);
            ModelCaseTrackerHelper.resolveCase(Trigger.newMap);
        }
    }
}