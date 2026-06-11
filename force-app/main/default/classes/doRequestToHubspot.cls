public class doRequestToHubspot {
    
    
    public static void doRequest(List<Contact> conList, String type){
        System.debug('called Callout' + conList);
        HttpRequest req = new HttpRequest();
        if(type == 'Insert'){
            req.setEndpoint('callout:HubSpotNamedCred/create');
        }else if(type == 'Update'){
            req.setEndpoint('callout:HubSpotNamedCred/update');
        }else if(type == 'Delete'){
            req.setEndpoint('callout:HubSpotNamedCred/archive');
        }
        
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Authorization', 'Bearer CLKQpZPUMxIrQlNQMl8kQEwrAh4ACAkIDAISAwEBAQECBBkEAQEBAQEBAQEGFQEBAQEBGBjjy5V1INXEgisom9-aATIUF36kbnjiPeQswdQi3FBcCkyjQks6R0JTUDJfJEBMKwNbAAhHBegBBfoBBY4CBMkCFfUCBpgDE_4DCBkfigGLAZABywHMAd4BlQKWAscC7QLeA-AD4QP7A_wDrO8FQhQDxqKeyOqTpXZlZ-9bbG60LyZyVEoDbmEyUgBaAGAAaNXEgitwAHgA');
        System.debug(req.getEndpoint());
        
        
        wrapperRequestHubSpot reqJSON = new wrapperRequestHubSpot();

        List<wrapperRequestHubSpot.cls_inputs> input = new List<wrapperRequestHubSpot.cls_inputs>();
        System.debug(conList);
        for(Contact c: conList){
            wrapperRequestHubSpot.cls_inputs inp = new wrapperRequestHubSpot.cls_inputs();
            inp.id = c.Hubspot_Contact_Id__c;
            wrapperRequestHubSpot.cls_properties prop = new wrapperRequestHubSpot.cls_properties();
            prop.email = c.Email;
            prop.firstname = c.FirstName;
            prop.lastname = c.LastName;
            inp.properties = prop;
            input.add(inp);
        }

        reqJSON.inputs = input;

        System.debug(reqJSON);
        String body = JSON.serialize(reqJSON);
        req.setBody(body);
        System.debug(req.getBody());
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if(type == 'Insert'){
            Map<Id, Contact> conMap = new Map<Id, Contact>([Select Id, FirstName, LastName, Email, Hubspot_Contact_Id__c from Contact Where Id in :conList]);

            List<Contact> conToUpdate = new List<Contact>();

            wrapperHubSpotResponse wrapRes = (wrapperHubSpotResponse)JSON.deserialize(res.getBody(), wrapperHubSpotResponse.class);

            if(res.getStatusCode() == 201){
                
                List<wrapperHubSpotResponse.cls_results> wp = wrapRes.results;
                System.debug(wp);
                for(Integer i = 0; i<conList.size(); i++){
                    Contact c = conList.get(i);
                    Contact up = conMap.get(c.Id);
                    wrapperHubSpotResponse.cls_results w = wp.get(i);
                    System.debug(w);
                    up.Hubspot_Contact_Id__c = (String)w.id; 
                    System.debug(up.Hubspot_Contact_Id__c);
                    conToUpdate.add(up);
                }
                System.debug(conToUpdate);

                try{
                    update conToUpdate;
                }catch(DmlException  error){    
                    System.debug(error.getMessage());
                    System.debug('Failed DML');
                }
                
                System.debug('Created Contacts');
                return;
            }
        }else if(type == 'Update'){
            if(res.getStatusCode() == 200){
                System.debug('Contacts Updated');
            }else{
                System.debug('Contacts Not Updated');
            }
            return;
        }else if(type == 'Delete'){
            if(res.getStatusCode() == 204){
                System.debug('Contacts Deleted');
            }else{
                System.debug('Contacts Not Deleted');
            }
            return;
        }

        
        
        
        System.debug('Not Created Contacts & Not Updated Also');
    }
}