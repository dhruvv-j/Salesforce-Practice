@RestResource(urlMapping='/getAccCont')
global class AccAndContAPI {
	
    @HttpPost
    global static string getAccounAndContact(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        Map<String,Object> mapObj = (Map<String,Object>)json.deserializeUntyped(str);
        List<Account> accs = [Select Name, NumberOfEmployees,(Select Name from Contacts) from Account
                            where Name = :String.valueOf(mapObj.get('Name')) LIMIT 1];
        if(accs.size() == 0){
            return 'No Account Exists with name '+String.valueOf(mapObj.get('Name'));
        }
        Account acc = accs[0];
        
        ResponseWrapper res = new ResponseWrapper();
        res.Name = acc.Name;
        res.NumberOfEmployees = acc.NumberOfEmployees;
        
        Map<String, ResponseWrapper.ContactWrapper> myMap = new Map<String, ResponseWrapper.ContactWrapper>();
        
        Integer i = 1;
        for(Contact con : acc.Contacts){
            ResponseWrapper.ContactWrapper cw = new ResponseWrapper.ContactWrapper();
            cw.Name = con.Name;
            myMap.put('Contact'+i,cw);
        }
        
        res.Contacts = myMap;
        String jsonString = json.serialize(res);
        return jsonString;
        
    }
    
}