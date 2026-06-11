public with sharing class DataImportController {

    @AuraEnabled
    public static List<String> loadCSVData(String documentId) {
        ContentVersion cv = [
            SELECT VersionData 
            FROM ContentVersion 
            WHERE ContentDocumentId = :documentId 
            LIMIT 1
        ];
        
        String csvString = cv.VersionData.toString();
        return csvString.split('\n');
    }

    @AuraEnabled
    public static List<Map<String, String>> getObjectFields(String objectName) {
        List<Map<String, String>> fieldList = new List<Map<String, String>>();
        
        Map<String, Schema.SObjectField> fieldMap = 
            Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();

        for (String fieldName : fieldMap.keySet()) {
            Schema.DescribeFieldResult fieldDescribe = fieldMap.get(fieldName).getDescribe();
            
            if (fieldDescribe.isCreateable()) {
                Map<String, String> fieldInfo = new Map<String, String>();
                fieldInfo.put('label', fieldDescribe.getLabel());
                fieldInfo.put('apiName', fieldDescribe.getName());
                fieldList.add(fieldInfo);
            }
        }
        return fieldList;
    }

    @AuraEnabled
    public static void insertRecords(List<Map<String, Object>> records, String objectName) {
        List<SObject> sobjectsToInsert = new List<SObject>();
        
        for (Map<String, Object> recordMap : records) {
            SObject sObj = Schema.getGlobalDescribe().get(objectName).newSObject();
            
            for (String fieldApiName : recordMap.keySet()) {
                sObj.put(fieldApiName, recordMap.get(fieldApiName));
            }
            
            sobjectsToInsert.add(sObj);
        }
        
        insert sobjectsToInsert;
    }
}