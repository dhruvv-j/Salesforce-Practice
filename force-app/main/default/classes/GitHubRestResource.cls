@RestResource(urlMapping='/githubResource')
global class GitHubRestResource {
    @HttpPost
    global static void caseClosed(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        System.debug('Yeh Hai Body --> '+str);
        
        wrapperReqRestWrapper wrapRestRes = (wrapperReqRestWrapper)JSON.deserialize(str, wrapperReqRestWrapper.class);
        wrapperReqRestWrapper.cls_issue issue = new wrapperReqRestWrapper.cls_issue();
        issue.id = wrapRestRes.issue.id;
        System.debug(wrapRestRes);
        Case c = [Select Id, Status, Issue_Id__c from Case where Issue_Id__c = :issue.id LIMIT 1];
        System.debug(c);

        if(wrapRestRes.action == 'Closed'){
            c.Status = 'Closed';
            try {
                Database.update(c);
            } catch (Exception error) {
                System.debug(error.getMessage());
            }
        }
    }
}