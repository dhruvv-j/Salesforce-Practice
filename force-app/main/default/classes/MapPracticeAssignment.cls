public class MapPracticeAssignment {
	public static Map<String, Contact> getContactMapByEmail() {
		List<Contact> con = [Select FirstName, LastName, Email From Contact Where Email != null];
        Map<String, Contact> myMap = new Map<String, Contact>();
        for(Contact c: con){
            myMap.put(''+c.Email, c);
        }
        System.debug(myMap);
        return myMap;
	}
    public static Map<String, List<Account>> getAccountMapByIndustry(){
        List<Account> acc = [Select Name, Industry,NumberOfEmployees from Account];
        Set<String> industry = new Set<String>();
        for(Account a: acc){
            industry.add(a.Industry);
        }
        
        Map<String, List<Account>> myMap = new Map<String, List<Account>>();
        for(String s: new List<String>(industry)){
            myMap.put(s, new List<Account>());
        }
        
        for(Account a: acc){
            myMap.get(a.Industry).add(a);
        }
        System.debug(myMap);
        for(String s: myMap.keySet()){
            System.debug(s);
            System.debug(myMap.get(s));
        }
        return myMap;
    }
    public static Map<String, List<Contact>> groupContactsByFirstLetter(){
        List<Contact> con = [Select FirstName, LastName, Email from Contact];
        //Set<String> firstLetter = new Set<String>();
        //for(Contact c: con){
        //    firstLetter.add(c.FirstName.substring(0,1));
        //}
        Map<String, List<Contact>> myMap = new Map<String, List<Contact>>();
        
        for(Contact c: con){
            myMap.put(c.FirstName.substring(0,1), new List<Contact>());
        }
        
        for(Contact c: con){
            myMap.get(c.FirstName.substring(0,1)).add(c);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, Decimal> calculateStageAmounts(){
        List<Opportunity> opp = [Select Name, StageName, Amount from Opportunity];
        Map<String, Decimal> myMap = new Map<String, Decimal>();
        for(Opportunity o: opp){
            myMap.put(o.StageName, 0);
        }
        for(Opportunity o: opp){
            myMap.put(o.StageName, myMap.get(o.StageName)+o.Amount);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Opportunity>> groupOpportunitiesByLeadSourceAndStage(){
        List<Opportunity> opp = [Select Name, StageName, LeadSource from Opportunity];
        Map<String, List<Opportunity>> myMap = new Map<String, List<Opportunity>>();
        
        for(Opportunity o: opp){
            myMap.put(o.LeadSource+'-'+o.StageName, new List<Opportunity>());
        }
        for(Opportunity o: opp){
            myMap.get(o.LeadSource+'-'+o.StageName).add(o);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Lead>> groupLeadsByStatus() {
        List<Lead> lead = [Select FirstName, LastName, Email, Status from Lead];
        Map<String, List<Lead>> myMap = new Map<String, List<Lead>>();
        
        for(Lead l: lead){
            myMap.put(l.Status, new List<Lead>());
        }
        for(Lead l: lead){
            myMap.get(l.Status).add(l);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Bank_Account__c>> getBankAccountsByRecordType(){
        List<Bank_Account__c> BA = [Select Name, RecordType.Name from Bank_Account__c];
        Map<String, List<Bank_Account__c>> myMap = new Map<String, List<Bank_Account__c>>();
        
        for(Bank_Account__c b: BA){
            myMap.put(b.RecordType.Name, new List<Bank_Account__c>());
        }
        for(Bank_Account__c b: BA){
            myMap.get(b.RecordType.Name).add(b);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Case>> getCasesByPriority(){
        Map<String, List<Case>> myMap = new Map<String, List<Case>>();
        List<Case> cases = [Select CaseNumber, Priority from Case];
        for(Case c: cases){
            myMap.put(c.Priority, new List<Case>());
        }
        for(Case c: cases){
            myMap.get(c.Priority).add(c);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, Integer> buildStudentMap(){
        List<Student__c> stud = [Select Name, CreatedBy.Name from Student__c];
        Map<String, Integer> myMap = new Map<String, Integer>();
        
        for(Student__c s: stud){
            myMap.put(s.CreatedBy.Name, 0);
        }
        for(Student__c s: stud){
            myMap.put(s.CreatedBy.Name, myMap.get(s.CreatedBy.Name)+1);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Account>> buildAccountMap(){
        Map<String, List<Account>> myMap = new Map<String, List<Account>>();
        List<Account> acc = [Select Name, BillingCountry from Account];
        for(Account a: acc){
            myMap.put(a.BillingCountry, new List<Account>());
        }
        
        for(Account a: acc){
            myMap.get(a.BillingCountry).add(a);
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<String, List<Contact>> getContactsByMailingState(){
        Map<String, List<Contact>> myMap = new Map<String, List<Contact>>();
        List<Contact> con = [Select Name, MailingState from Contact];
        for(Contact c: con){
            if(c.MailingState != null){
                myMap.put(c.MailingState, new List<Contact>());
            }
        }
        
        for(Contact c: con){
            if(c.MailingState != null){
                myMap.get(c.MailingState).add(c);
            }
        }
        System.debug(myMap);
        return myMap;
    }
    public static Map<Id, List<Faculty__c>> getFacultyByOwner(){
        Map<Id, List<Faculty__c>> myMap = new Map<Id, List<Faculty__c>>();
        List<Faculty__c> faculty = [Select Name, OwnerId from Faculty__c];
        for(Faculty__c f: faculty){
            myMap.put(f.OwnerId, new List<Faculty__c>());
        }
        for(Faculty__c f: faculty){
            myMap.get(f.OwnerId).add(f);
        }
        System.debug(myMap);
        return myMap;
    }
}