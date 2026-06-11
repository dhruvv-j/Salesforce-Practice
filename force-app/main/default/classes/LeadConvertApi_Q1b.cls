@RestResource(urlMapping='/convertLead')
global class LeadConvertApi_Q1b {
    
    global class LeadConvertWrapper{
        public String LeadName;
        public Boolean Create_opp;
    }
    
    @HttpPost
    global static string convertLeadApi(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        List<LeadConvertWrapper> requestList = (List<LeadConvertWrapper>)json.deserialize(str, List<LeadConvertWrapper>.class);
		List<String> responses = new List<String>();
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        
        for(LeadConvertWrapper reqObj : requestList){
            try{
                Lead ld = [Select Id from Lead
                          Where Name = :reqObj.LeadName Limit 1];
                Database.LeadConvert lc = new Database.LeadConvert();
                lc.setLeadId(ld.Id);
                lc.setConvertedStatus(convertStatus.MasterLabel); 
                lc.setDoNotCreateOpportunity(!reqObj.Create_opp);
                
                Database.LeadConvertResult result = Database.convertLead(lc);
                if(result.isSuccess()){
                    responses.add(ld.Id);
                }
            }
            catch(Exception e){
                System.debug(e.getMessage());
            }
        }
		return 'These Leads are Converted : '+responses;
    }
}