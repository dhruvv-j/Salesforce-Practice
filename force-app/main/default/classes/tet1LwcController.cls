public class tet1LwcController {
    @AuraEnabled(cacheable = true)
    public static string getObjectName(Id recordId){
        String objName = recordId.getSObjectType().getDescribe().getName();
        return objName;
    }
    
    @AuraEnabled(cacheable = true)
    public static Map<String, Object> getObjectApiName(Id recordId){
        String objApiName = ''+recordId.getSObjectType();
        System.debug('APi Object Name = '+objApiName);

        String s = 'Select Id, Name from '+ objApiName + ' WHERE Id = :recordId';
        SObject obj = Database.query(s);
        Map<String, Object> output = new Map<String, Object>();

        output.put('Id', obj.get('Id'));
        output.put('Name', obj.get('Name'));
        

        return output;

    }

    @AuraEnabled(cacheable = true)
    public static List<String> getAllRelatedListNames(Id recordId){
        SObjectType objApiName = recordId.getSObjectType();
        Schema.DescribeSObjectResult R = objApiName.getDescribe();
        List<String> listOfRelatedObject = new List<String>();
        for (Schema.ChildRelationship childrelationship: R.getChildRelationships()){
            String objectName = ''+childrelationship.getChildSObject();
            if(objectName.substring(objectName.length()-3,objectName.length()).equalsIgnoreCase('__c')){
                listOfRelatedObject.add(''+childrelationship.getChildSObject());
            }
            
            // system.debug('child object API names===>' +childrelationship.getChildSObject());
        }
        System.debug('List of Child Records'+ listOfRelatedObject);
        return listOfRelatedObject;
    }

    // @AuraEnabled(cacheable = true)
    // public static String getRelatedObjectName(String Name){
    //     String objName = Name.getSObjectType().getDescribe().getName();
    //     return objName;
    // }

    @AuraEnabled(cacheable = true)
    public static List<SObject> getRecords(String apiName){
        String query = 'Select Id, Name from '+apiName+' Where Id != null LIMIT 3';
        List<SObject> records = Database.query(query);
        return records;
    }
}