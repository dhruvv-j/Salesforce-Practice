global class tet3BatchClass implements Database.Batchable<SObject>, Database.AllowsCallouts {
    List<Meeting__c> setMeet = new List<Meeting__c>();
    // Assigning query string to global variable
    public tet3BatchClass(List<Meeting__c> getMeet) {
        setMeet = getMeet;
    }
    // collect the batches of records or objects to be passed to execute
    global List<Meeting__c> start(Database.BatchableContext bc) {
        return setMeet;
    }

    // deleting the received chunk of records
    global void execute(Database.BatchableContext bc, List<Meeting__c> scope) {
        
        List<Vendor_Meeting__c> vm = [SELECT Id, Vendor__c, Meeting__c FROM Vendor_Meeting__c Where Meeting__c in :scope];
        List<Id> vendorId = new List<Id>();
        for(Vendor_Meeting__c v: vm){
            vendorId.add(v.Vendor__c);
        }

        Map<Id, Account> vendorMap= new Map<Id, Account>([SELECT Id, Phone FROM Account Where Id in :vendorId]);

        for(Meeting__c m : scope){
            for(Vendor_Meeting__c v: vm){
                if(m.Id == v.Meeting__c){
                    Account a = vendorMap.get(v.Vendor__c);
                    tet3MeetingVendor.doRequest(a, m);
                }
            }
        }


    }

    global void finish(Database.BatchableContext BC){
        System.debug('Finished Processing');
    }
}

// This is how the batch class is called.
//Id batchInstanceId = Database.executeBatch(new DeleteAccounts('SELECT Id FROM Account'));