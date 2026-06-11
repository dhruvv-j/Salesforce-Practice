global class MyBatchClass implements Database.Batchable<sObject>,Database.AllowsCallouts {

    // Define the query for the batch
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('Select Id, Lattitude__c, Longitude__c from Property_Detail__c');
    }

    // Define the operations to perform on each batch
    global void execute(Database.BatchableContext bc, List<Property_Detail__c> scope) {
        
        for (Property_Detail__c p : scope) {
            getWeatherInfo.weatherInfo(p.Lattitude__c, p.Longitude__c, p.Id);
        }
        
    }

    // Define final actions after the batch completes
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch processing completed.');
    }
}