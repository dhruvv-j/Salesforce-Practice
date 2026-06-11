public class HubSpotHelper {
    public static void createConOnHubSpot(List<Contact> conList){
        List<Contact> conToAddOnHubspot = new List<Contact>();
        for(Contact c: conList){
            if(c.AccountId == null){
                conToAddOnHubspot.add(c);
            }
        }
        HubSpotBatch m = new HubSpotBatch(conToAddOnHubspot,'Insert');
        Database.executeBatch(m);
    }
    public static void updateConOnHubSpot(Map<Id, Contact> newConData, Map<Id, Contact> oldConData){
        List<Contact> conToUpdtOnHubspot = new List<Contact>();
        List<Contact> conToDel = new List<Contact>();

        for(Id c: oldConData.keySet()){
            if(newConData.get(c).AccountId == null && newConData.get(c).Hubspot_Contact_Id__c != '' && newConData.get(c).Hubspot_Contact_Id__c != null && oldConData.get(c).Hubspot_Contact_Id__c != null && oldConData.get(c).Hubspot_Contact_Id__c != ''){
                conToUpdtOnHubspot.add(newConData.get(c));
            }
            if(newConData.get(c).AccountId != null && oldConData.get(c).AccountId == null && newConData.get(c).Hubspot_Contact_Id__c != '' && newConData.get(c).Hubspot_Contact_Id__c != null){
                conToDel.add(newConData.get(c));
            }
        }
        
        System.debug(conToUpdtOnHubspot);
        if(conToUpdtOnHubspot.size() != 0){
            HubSpotBatch m = new HubSpotBatch(conToUpdtOnHubspot,'Update');
            Database.executeBatch(m);
        }

        System.debug(conToDel);
        if(conToDel.size() != 0){
            HubSpotBatch m = new HubSpotBatch(conToDel,'Delete');
            Database.executeBatch(m);
        }
        
    }
}