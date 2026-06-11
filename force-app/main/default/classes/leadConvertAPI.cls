@RestResource(urlMapping='/convertLeads')
global class leadConvertAPI {
    
    @HttpPost
    global static string convertLeadApi(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        List<Object> requestList = (List<Object>)json.deserializeUntyped(str);
        Map<String, String> myMap = new Map<String, String>();
        for(Object o: requestList){
            Map<String, Object> m = (Map<String, Object>)o;
            myMap.put(String.valueOf(m.get('LeadName')), String.valueOf(m.get('Create_opp')));
        }
        List<Lead> leadList = [Select Id, Name from Lead Where Name In :myMap.keySet() and IsConverted = false];
        
		List<String> responses = new List<String>();
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        
        for(Lead lds: leadList){
           	Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(lds.Id);
            lc.setConvertedStatus(convertStatus.MasterLabel); 
            lc.setDoNotCreateOpportunity(!Boolean.valueOf(myMap.get(lds.Name)));
            
            Database.LeadConvertResult result = Database.convertLead(lc);
            if(result.isSuccess()){
                responses.add(result.getLeadId());
            }
        }
        String resp = json.serialize('These Leads are Converted : '+responses);
		return resp;
    }
}