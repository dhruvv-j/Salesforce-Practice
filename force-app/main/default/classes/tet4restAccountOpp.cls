@RestResource(urlMapping='/tet4RestApi')
global class tet4restAccountOpp {
    
    @HttpPost
    global static String myMethod(){
        //Handle Request
        RestRequest req = RestContext.request; //
        String str = req.requestBody.toString();//(JSON to String) we are converting it into string because after that we want a map of it
        List<tet4JSONRequestwrapper> wr = (List<tet4JSONRequestwrapper>)JSON.deserialize(str, List<tet4JSONRequestwrapper>.class);
        System.debug('data from JSON - '+ wr);
        
        List<Account> insertAcc = new List<Account>();
        List<Account> updAcc = new List<Account>();
        List<Account> finalUpdAcc = new List<Account>();
        List<Account> allJSONAcc = new List<Account>();
        
        // Map<String, DateTime> mapIdDateTime = new Map<String, DateTime> ();
        Set<String> externalAccIds = new Set<String>();
        Set<String> internalAccIds = new Set<String>();
        
        
        
        Map<String, List<String>> mapJson = new Map<String, List<String>>();
        for(tet4JSONRequestwrapper w: wr){
            tet4JSONRequestwrapper.cls_Account a = w.Account;
            // if(!mapIdDateTime.containsKey(a.company_external_system_id)){
                //     mapIdDateTime.put(a.company_external_system_id, a.External_last_modified_datetime);
            // }
            Account ac = new Account(Name = a.name, company_external_system_id__c = a.company_external_system_id, External_last_modified_datetime__c = a.External_last_modified_datetime);
            allJSONAcc.add(ac);
            externalAccIds.add(a.company_external_system_id);
        }
        
        List<Account> matchedAcc = [Select Id, Name, company_external_system_id__c, LastModifiedDate from Account Where company_external_system_id__c in :externalAccIds];
        
        for(Account a: matchedAcc){
            internalAccIds.add(a.company_external_system_id__c);
        }
        for(Account a: allJSONAcc){
            if(!internalAccIds.contains(a.company_external_system_id__c)){
                insertAcc.add(a);
            }else {
                updAcc.add(a);
            }
        }
        
        List<String> insertFailed = new List<String>();
        for(Account a: matchedAcc){
            for(Account u: updAcc){
                if(a.company_external_system_id__c == u.company_external_system_id__c){
                    System.debug(u.External_last_modified_datetime__c+' -->>-- '+a.LastModifiedDate.addHours(5).addMinutes(30));
                    if(u.External_last_modified_datetime__c > a.LastModifiedDate.addHours(5).addMinutes(30)){
                        
                        finalUpdAcc.add(u);
                    }else{
                        insertFailed.add(u.Name);
                    }
                }
            }
        }
        finalUpdAcc.addAll(insertAcc);
        
        
        Integer success = 0;
        
        
        try {
            
            Database.UpsertResult[] srList = Database.upsert(finalUpdAcc , Account.company_external_system_id__c, false);
            for(Integer i = 0; i<srList.size(); i++){
                Database.UpsertResult sr = srList[i];
                Account origAcc = finalUpdAcc[i];
                
                
                if(sr.isSuccess()){
                    success++;
                }
                else{
                    insertFailed.add(origAcc.Name);
                }
            }
            
        } catch(Exception e) {
            System.debug(e.getMessage());
        }
        
        List<Id> accIds = new List<Id>();
        for(Account a: finalUpdAcc){
            accIds.add(a.Id);
        }
        Map<Id, Account> accMap = new Map<Id, Account>([Select Id, company_external_system_id__c from Account Where Id in :accIds]);
        Map<String, Account> extIdAccMap = new Map<String, Account>();
        for(Id i: accMap.keySet()){
            extIdAccMap.put(accMap.get(i).company_external_system_id__c, accMap.get(i));
        }
        
        
        
        // wrapperReq wr = (wrapperReq)json.deserialize(str, wrapperReq.class);
        // System.debug(wr.lat+' - '+wr.lon);
        
        
        
        
        
        
        //Process Opportunity
        List<Opportunity> insertOpp = new List<Opportunity>();
        List<Opportunity> updOpp = new List<Opportunity>();
        List<Opportunity> finalUpdOpp = new List<Opportunity>();
        List<Opportunity> allJSONOpp = new List<Opportunity>();
        
        // Map<String, DateTime> mapIdDateTime = new Map<String, DateTime> ();
        Set<String> externalOppIds = new Set<String>();
        Set<String> internalOppIds = new Set<String>();
        
        for(tet4JSONRequestwrapper w: wr){
            tet4JSONRequestwrapper.cls_Account a = w.Account;
            List<tet4JSONRequestwrapper.cls_Opportunities> b = a.Opportunities;
            
            for(tet4JSONRequestwrapper.cls_Opportunities o: b){
                if(!extIdAccMap.containsKey(a.company_external_system_id)){
                    continue;
                }
                try {
                    System.debug(extIdAccMap.get(a.company_external_system_id).Id);
                } catch (Exception e) {
                    System.debug('Mai hi hu dikkat');
                }
                System.debug(o.external_last_modified_datetime+' - '+o.external_system_id+' - '+o.Amount+' - '+o.LeadSource+' - '+extIdAccMap.get(a.company_external_system_id).Id);
                try{
                    Opportunity opp = new Opportunity(Name = o.name, Amount=o.Amount, StageName=o.Stage, external_system_id__c = o.external_system_id, external_last_modified_datetime__c = o.external_last_modified_datetime, LeadSource = o.LeadSource, AccountId = extIdAccMap.get(a.company_external_system_id).Id, CloseDate = System.today());

                    System.debug('account id - '+extIdAccMap.get(a.company_external_system_id));
                    allJSONOpp.add(opp);
                    externalOppIds.add(o.external_system_id);
                }catch(Exception e){
                    System.debug(e.getMessage()+'----'+e.getCause()+'---'+e.getStackTraceString()+'---'+e.getLineNumber()+'---'+e.getTypeName());
                }

                
            }
            System.debug('all Opp - '+allJSONOpp);
        }
        
        List<Opportunity> matchedOpp = [Select Id, Name, external_system_id__c, LastModifiedDate from Opportunity Where external_system_id__c in :externalOppIds];

        System.debug('matched Opp - '+matchedOpp);
        
        for(Opportunity a: matchedOpp){
            internalOppIds.add(a.external_system_id__c);
        }

        System.debug('Internal Opp Id - '+internalOppIds);

        for(Opportunity a: allJSONOpp){
            if(!internalOppIds.contains(a.external_system_id__c)){
                insertOpp.add(a);
            }else {
                updOpp.add(a);
            }
        }

        System.debug('insert Opp - '+insertOpp);
        System.debug('upd Opp - '+ updOpp);
        
        for(Opportunity a: matchedOpp){
            for(Opportunity u: updOpp){
                if(a.external_system_id__c == u.external_system_id__c){
                    System.debug(u.external_last_modified_datetime__c+' -->>-- '+a.LastModifiedDate.addHours(5).addMinutes(30));
                    System.debug('accound Id Last check - '+ u.AccountId);
                    if(u.external_last_modified_datetime__c > a.LastModifiedDate.addHours(5).addMinutes(30) && u.AccountId != null){
                        System.debug('true');
                        finalUpdOpp.add(u);
                    }
                }
            }
        }

        System.debug('Final upd Opp - '+ finalUpdOpp);

        finalUpdOpp.addAll(insertOpp);

        System.debug('Final upd Opp Add krdi aur - '+ finalUpdOpp);
        
        try {
            Database.UpsertResult[] srList = Database.upsert(finalUpdOpp , Opportunity.external_system_id__c, false);
            System.debug(srList);
        } catch(Exception e) {
            System.debug(e.getMessage());
        }
        
        
        
        //Send Response
        //String jsonString = JSON.serialize(response);
        String resp = 'Total number of records processed :- '+ String.valueOf(allJSONOpp.size())+' Successful Records :- '+ String.valueOf(success) +' Failed Records :- '+ String.valueOf(allJSONOpp.size()-success);
        return resp;
    }
}