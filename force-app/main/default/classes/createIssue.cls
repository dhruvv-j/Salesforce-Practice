public class createIssue {
    public static void createNewIssue(Id caseId,String Subject, String Description){
        HttpRequest req = new HttpRequest();

        GithubCredentials__c gc = GithubCredentials__c.getValues('GithubKeys');
        req.setEndpoint('callout:GithubNamedCred/'+gc.User_Name__c+'/'+gc.Repo_Name__c+'/issues');
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer '+gc.Acces_Token__c);
        req.setHeader('Content-Type', gc.Content_Type__c);

        RequestWrapperCallout reqW = new RequestWrapperCallout();
        reqW.title = Subject;
        reqW.body = Description;
        

        String reqBody = JSON.serialize(reqW);
        req.setBody(reqBody);
        System.debug(req.getBody());

        Http http = new Http();
        HttpResponse res = http.send(req);
        wrapperResponseCallout resWrap = (wrapperResponseCallout)JSON.deserialize(res.getBody(), wrapperResponseCallout.class);
        System.debug(resWrap);

        Case caseToUpdate = new Case();
        if(res.getStatusCode() == 201){
            caseToUpdate = [Select Id, Issue_Id__c from Case Where Id = :caseId LIMIT 1];
            caseToUpdate.Issue_Id__c = ''+resWrap.id;
            System.debug(caseToUpdate);

            try {
                Database.update(caseToUpdate);
            } catch (Exception e) {
                System.debug(e.getMessage());
            }

            System.debug('Issue Created');

            return;
        }
        System.debug(res.getStatusCode());
        System.debug('No Issue Created');
    }
}