public class GitHubHelper {
    public static void sendCaseForIssue(List<Case> caseList) {
        List<Case> caseToSend = new List<Case>();
        for(Case c: caseList){
            if(c.Issue_Id__c == null){
                caseToSend.add(c);
            }
        }

        if(caseToSend.size() != 0){
            GitHubBatch m = new GitHubBatch(caseToSend);
            Database.executeBatch(m);
        }
        
    }
}