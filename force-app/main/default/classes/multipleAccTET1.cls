@RestResource(urlMapping='/newAccount')
global class multipleAccTET1 {
    @HttpPost
    global static void createAccount(){

        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String str = req.requestBody.toString();
        List<WrapperRestReq> scope = (List<WrapperRestReq>)JSON.deserialize(str, List<WrapperRestReq>.class);
        System.debug('Values from Wrapper Class '+ JSON.serializePretty(scope));
        List<Map<String, Object>> responseList = new List<Map<String, Object>>();
        List<Account> parents = new List<Account>();
        List<Account> childAcc = new List<Account>();
        List<Contact> contactOfChild = new List<Contact>();
        List<Contact> contactOfParent = new List<Contact>();
        
        // RestBatchTet1 r = new RestBatchTet1(wrr);
        // Database.executeBatch(r);
        try{
            for(WrapperRestReq w: scope){
                Account parent = new Account();
                parent.Name = w.Name;
                if(w.AnnualRevenue > 0){
                    parent.AnnualRevenue = w.AnnualRevenue;
                    parents.add(parent);
                }
            }
            // Database.SaveResult[] srList = Database.insert(parents, false);
            
            try {
                Database.insert(parents);
            } catch (Exception error) {
                System.debug('Parent Acc Insert Error '+error.getMessage());
            }

            //child Accounts
            System.debug('Parent Accs - '+ parents);
            Integer parentInd = 0;

            for(Integer i = 0; i<scope.size(); i++){
                Map<String, Object> response = new Map<String, Object>();
                if(scope.get(i).AnnualRevenue > 0){
                    Decimal annualRev = scope.get(i).AnnualRevenue/scope.get(i).NoOfAccount;
                    for(Integer j = 1; j <= scope.get(i).NoOfAccount; j++){
                        Account child = new Account();
                        child.Name = 'Mera Bacha hai tu '+scope.get(i).Name+' '+j;
                        child.AnnualRevenue = annualRev;
                        child.ParentId = parents.get(parentInd).Id;
                        childAcc.add(child);
                    }
                    response.put('Status', 'Success');
                    response.put('Account Id', parents.get(parentInd).Id);
                    response.put('Message', 'Account and related record created successfully');
                    responseList.add(response);
                    parentInd++;
                }else{
                    response.put('Status', 'Error');
                    response.put('Account Id', null);
                    response.put('Message', 'Annual Revenue must be greater than zero.');
                    responseList.add(response);
                }
                
            }
            try {
                Database.insert(childAcc);
            } catch (Exception error) {
                System.debug('Child Acc Insert Error '+error.getMessage());
            }

            System.debug('Child Accs - '+ childAcc);
            //contacts Insertion
            Integer acStartInd = 0;
            Integer acEndInd = 0;
            Integer pId = 0;
            for(Integer i = 0; i<scope.size(); i++){
                if(scope.get(i).AnnualRevenue > 0){
                    acEndInd += scope.get(i).NoOfAccount;
                    if(scope.get(i).ContactPerAccount == 'true'){
                        for(Integer k = acStartInd; k<acEndInd; k++){
                            for(Integer j = 1; j <= scope.get(i).NoOfContact; j++){
                                Contact childCon = new Contact();
                                childCon.LastName = scope.get(i).Name+' Contact '+j;
                                childCon.AccountId = childAcc.get(k).Id;
                                contactOfChild.add(childCon);
                            }
                        }
                        
                    }else{
                        for(Integer j = 1; j <= scope.get(i).NoOfContact; j++){
                            Contact childCon = new Contact();
                            childCon.LastName = scope.get(i).Name+' Contact '+j;
                            childCon.AccountId = parents.get(pId).Id;
                            contactOfParent.add(childCon);
                        }
                    }
                    acStartInd = acEndInd;
                    pId++;
                }
                
                
            }
            try {
                Database.insert(contactOfParent);
                Database.insert(contactOfChild);
            } catch (Exception error) {
                System.debug('Con Insert Error '+error.getMessage());
            }
            System.debug('Contacts CA- '+ contactOfChild);
            System.debug('Contacts P- '+ contactOfParent);
            //response Making
            res.addHeader('Content-Type', 'application/json');
            res.statusCode = 201;
            res.responseBody = Blob.valueOf(JSON.serialize(responseList));

        }
        catch(Exception e){
            System.debug(e.getMessage());
            res.statusCode = 400;
        }

           
    }
}