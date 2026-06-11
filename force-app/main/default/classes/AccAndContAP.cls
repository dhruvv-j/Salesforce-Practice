@RestResource(urlMapping='/getAccCon')
global class AccAndContAP {
	
    @HttpPost
    global static string getAccounAndContact(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        Map<String,Object> mapObj = (Map<String,Object>)json.deserializeUntyped(str);
        Account acc = [Select Name, NumberOfEmployees,(Select Name from Contacts) from Account
                            where Name = :String.valueOf(mapObj.get('Name')) LIMIT 1];
        
        String res = '{"Contacts":';
        
        for(integer i = 0; i<acc.Contacts.size();i++){
            if(i != acc.Contacts.size()-1){
                res += '{"Contact'+(i+1)+'"={"Name"="'+acc.Contacts.get(i).Name+'"},';
            } else {
                res += '{"Contact'+(i+1)+'"={"Name"="'+acc.Contacts.get(i).Name+'"}},"Name"="'+acc.Name+'","NumberOfEmployees"='+acc.NumberOfEmployees;
            }
        }
        
        return res;
        
    }
}