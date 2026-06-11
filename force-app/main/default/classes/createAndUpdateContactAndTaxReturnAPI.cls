@RestResource(urlMapping='/createCTR')
global class createAndUpdateContactAndTaxReturnAPI {
	@HttpPost
    global static String myMethod(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        List<ContactAndTaxWrapper> ctr = (List<ContactAndTaxWrapper>)JSON.deserialize(str, List<ContactAndTaxWrapper>.class);
        List<Contact> conToUpsert = new List<Contact>();
        List<Tax_Return__c> trToUpsert = new List<Tax_Return__c>();
        Map<String, Id> emailToConId = new Map<String, Id>();
        List<String> emails = new List<String>();
        
        for(ContactAndTaxWrapper catr: ctr){
            Contact parent = new Contact(LastName=catr.Name, Email=catr.Email);
            emails.add(catr.Email);
            conToUpsert.add(parent);
            
			            
        }
   		
        Database.UpsertResult[] srList = Database.upsert(conToUpsert, Contact.fields.Email, false);
        Integer succCount = 0;
        Integer failCount = 0;
        TaxResponseWrapper trw = new TaxResponseWrapper();
        List<TaxResponseWrapper.recordClass> rcList =  new List<TaxResponseWrapper.recordClass>();
        
        for (Integer i = 0; i<srList.size(); i++) {
            Database.UpsertResult sr = srList[i];
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                succCount++;
            }
            else {
                failCount++;
                // Operation failed, so get all errors
                TaxResponseWrapper.recordClass rc = new TaxResponseWrapper.recordClass();
				String errors = '';
                for(Database.Error err : sr.getErrors()) {
                    errors += err.getMessage();
                }
                rc.error = errors;
                rc.record = conToUpsert[i].Email;
                rcList.add(rc);
            }
        }
        
        for(Contact c: conToUpsert){
            emailToConId.put(c.Email,c.Id);
        }
        
        for(ContactAndTaxWrapper catr: ctr){
            
            List<ContactAndTaxWrapper.TaxClass> sals = new List<ContactAndTaxWrapper.TaxClass>(catr.Salaries);
            for(ContactAndTaxWrapper.TaxClass tC: sals){
                Tax_Return__c tr = new Tax_Return__c(Amount__c = tC.Amount, Month__c=tC.Month, External_Id__c =tC.externalId,Contact__c=(Id)(emailToConId.get(catr.Email)));
                trToUpsert.add(tr);
            }
			            
        }
        Database.UpsertResult[] srList2 = Database.upsert(trToUpsert, Tax_Return__c.fields.External_Id__c, false);
        
        for (Integer i = 0; i<srList2.size(); i++) {
            Database.UpsertResult sr = srList2[i];
            if (sr.isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                succCount++;
            }
            else {
                failCount++;
                // Operation failed, so get all errors
                TaxResponseWrapper.recordClass rc = new TaxResponseWrapper.recordClass();
				String errors = '';
                for(Database.Error err : sr.getErrors()) {
                    errors += err.getMessage();
                }
                rc.error = errors;
                rc.record = trToUpsert[i].External_Id__c;
                rcList.add(rc);
            }
        }
        trw.SuccessCount = succCount;
        trw.FailedCount = failCount;
        trw.Records = rcList;
        
        String jsonString = JSON.serialize(trw);
		return jsonString;
        
        //System.debug(conToUpsert);
        //System.debug(trToUpsert);
        
        
        
        
        
    }
}