@RestResource(urlMapping='/CreateAccOpp')
global class CreateAccOppAPI {
	@HttpPost
    global static Map<String, String> accOpp(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        List<Object> mapList = (List<Object>)json.deserializeUntyped(str);
        
        Map<String, List<Object>> myMap = new Map<String, List<Object>>();
        List<Opportunity> opp = new List<Opportunity>();
        List<Account> acc = new List<Account>();
        
        for(Object o: mapList){
            Map<String, Object> m = (Map<String, Object>)o;
            acc.add(new Account(Name=String.valueOf(m.get('AccountName'))));
            List<Object> opps = (List<Object>)m.get('Opportunities');
            
            myMap.put(String.valueOf(m.get('AccountName')),opps);
        }
        
        List<Map<String,Object>> listOfOppMap = new List<Map<String,Object>>();
        Map<String,String> res = new Map<String, String>();
        Database.SaveResult[] srList = Database.insert(acc,false);
        for(Integer i = 0; i<srList.size(); i++){
            Database.SaveResult sr = srList[i];
            Account origAcc = acc[i];
            
            
            if(sr.isSuccess()){
                res.put(origAcc.name,'Account Successfully Created');
                for(Object o: myMap.get(origAcc.Name)){
                    Map<String,Object> opn = (Map<String,Object>)o;
                    opn.put('AccountId',sr.getId());
                    listOfOppMap.add(opn);
                }
            }else{
                res.put(origAcc.name, 'Account Creation failed with related opportunity');
            }
        }
        
        for(Map<String,Object> mp: listOfOppMap){
            opp.add(new Opportunity(Name=String.valueOf(mp.get('Name')),
                                    StageName=String.valueOf(mp.get('Stage')),
                                    CloseDate=Date.valueOf(String.valueOf(mp.get('closedDate'))),
                                   AccountId=(Id)mp.get('AccountId')));
        }
        
        Database.SaveResult[] srOppList = Database.insert(opp,false);
        for(Integer i = 0; i<srOppList.size(); i++){
            Database.SaveResult sOL = srOppList[i];
            if(sOL.isSuccess()){
                res.put(opp.get(i).Name, 'Opportunity Inserted Successfully');
            }else{
                res.put(opp.get(i).Name, 'Opportunity Insertion Failed');
            }
        }
        return res;
        
    }
}