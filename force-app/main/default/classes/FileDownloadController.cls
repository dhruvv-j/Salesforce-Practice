public with sharing class FileDownloadController {

    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getObjectData(String objectName, String fields) {
        // Validate inputs
        if (String.isBlank(objectName) || String.isBlank(fields)) {
            throw new AuraHandledException('Object name and fields are required.');
        }

        // Convert comma-separated fields into list
        List<String> fieldList = new List<String>();
        for (String f : fields.split(',')) {
            fieldList.add(f.trim());
        }

        // Build dynamic SOQL query
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM ' + objectName + ' LIMIT 5000';

        List<SObject> records;
        try {
            records = Database.query(query);
        } catch (Exception e) {
            throw new AuraHandledException('Invalid query: ' + e.getMessage());
        }

        // Convert SObject records into List<Map<String, Object>>
        List<Map<String, Object>> result = new List<Map<String, Object>>();

        for (SObject record : records) {
            Map<String, Object> row = new Map<String, Object>();
            for (String field : fieldList) {
                row.put(field, record.get(field));
            }
            result.add(row);
        }

        return result;
    }
}