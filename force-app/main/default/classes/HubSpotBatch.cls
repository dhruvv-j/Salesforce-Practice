global class HubSpotBatch implements Database.Batchable<SObject>, Database.AllowsCallouts  {
    public String typeSet = '';
    public List<Contact> conSet = new List<Contact>();
    public HubSpotBatch(List<Contact> conGet, String typeGet) {
        typeSet = typeGet;
        conSet = conGet;
    }
    global List<Contact> start(Database.BatchableContext bc){
        System.debug(conSet);
        return conSet;
    }

    global void execute(Database.BatchableContext bc, List<Contact> scope){
        System.debug(scope);
        System.debug(typeSet);
        doRequestToHubspot.doRequest(scope, typeSet);
    }

    global void finish(Database.BatchableContext bc){
        System.debug('Batch Processing finished');
    }
}