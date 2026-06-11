public class GitHubBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public List<Case> caseSet = new List<Case>();
    public GitHubBatch(List<Case> caseGet){
        caseSet = caseGet;
    }

    public List<Case> start(Database.BatchableContext bc){
        return caseSet;
    }
    public void execute(Database.BatchableContext bc, List<Case> scope){
        

        
        for(Case c: scope){
            createIssue.createNewIssue(c.Id, c.Subject, c.Description);
        }

    }
    public void finish(Database.BatchableContext bc){
        System.debug('Batch Processing Finished');
    }
}