public class SchemaClassPractice {
    public static Map<DisplayType, List<sObjectField>> getFieldAndDataTypeFromObject(String obj){
        Map<String, sObjectType> allObj = Schema.getGlobalDescribe();
        sObjectType myObj = allObj.get(obj);
        DescribeSObjectResult objDes = myObj.getDescribe();
        
        Map<String, sObjectField> allFields = objDes.fields.getMap();
        
        Map<DisplayType, List<sObjectField>> res = new Map<DisplayType, List<sObjectField>>();
        
        for(String f: allFields.keySet()){
            DescribeFieldResult fieldRes = allFields.get(f).getDescribe();
            res.put(fieldRes.getType(), new List<sObjectField>());
        }
        
        for(String f: allFields.keySet()){
            DescribeFieldResult fieldRes = allFields.get(f).getDescribe();
            res.get(fieldRes.getType()).add(allFields.get(f));
        }
        System.debug(res);
        
        return res;
    }
    public static List<PicklistEntry> getAllValuesFromPicklist(String obj, String pickList){
        Map<String, sObjectType> allObj = Schema.getGlobalDescribe();
        sObjectType myObj = allObj.get(obj);
        DescribeSObjectResult objDes = myObj.getDescribe();
        
        Map<String, sObjectField> allFields = objDes.fields.getMap();
        
        
        DescribeFieldResult fieldRes = allFields.get(pickList).getDescribe();
        List<PicklistEntry> values = new List<PicklistEntry>(fieldRes.getPicklistValues());
        
       
        System.debug(values);
        
        return values;
    }
	public static List<sObjectField> getCustomFields(String obj){
        Map<String, sObjectType> allObj = Schema.getGlobalDescribe();
        sObjectType myObj = allObj.get(obj);
        DescribeSObjectResult objDes = myObj.getDescribe();
        
        Map<String, sObjectField> allFields = objDes.fields.getMap();
        List<sObjectField> custField = new List<sObjectField>();
        for(String key: allFields.keySet()){
            if(key.contains('__c')){
                custField.add(allFields.get(key));
            }
        }
        System.debug(custField);
        return custField;
        
    }
    public static void fieldAccessebility(String obj, String fieldName){
        Map<String, sObjectType> allObj = Schema.getGlobalDescribe();
        sObjectType myObj = allObj.get(obj);
        DescribeSObjectResult objDes = myObj.getDescribe();
        
        Map<String, sObjectField> allFields = objDes.fields.getMap();
        sObjectField custField = allFields.get(fieldName);
        DescribeFieldResult fieldResult = custField.getDescribe();
        
        System.debug(fieldResult.isAccessible());
        System.debug(fieldResult.isUpdateable());
        System.debug(fieldResult.isCreateable());
        
    }
}