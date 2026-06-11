public class DMLAssignment {
    public static void appendingName(){
        List<Student__c> stud = [Select Student_Name__c from Student__c
                                where Student_Name__c like 'S%'];
        for(integer i = 0; i<stud.size(); i++){
            stud.get(i).Student_Name__c = stud.get(i).Student_Name__c + ' Test ' + i;
        }
        Database.update(stud,false);
    }
    
    public static void createOpportunitiesWithoutLinks(){
        List<Account> acc = [Select Name, (Select id from Opportunities) from Account];
        
        List<Account> accWithZeroOpp = new List<Account>();
        for(Account a: acc){
            if(a.Opportunities.size() == 0){
                accWithZeroOpp.add(a);
            }
        }
        System.debug(accWithZeroOpp);
        for(Account a: accWithZeroOpp){
            Date d = System.today();
            Opportunity o = new Opportunity(Name = a.Name+' First Opportunity', CloseDate = d+30, StageName = 'Prospecting', accountId = a.Id);
            Database.insert(o,false);
        }
    }
    public static void manipulateAccountAndContact(){
        Account a = new Account(Name = 'Unive Container');
        Database.insert(a,false);
        Contact c = new Contact(LastName = 'Carter last',accountId = a.Id);
        Database.insert(c,false);
        Account toDel = [Select Id, Name from Account Where name Like 'Unive Con%'];
        System.debug(toDel);
        Database.delete(toDel);
        Account toUnDel = [Select Id, Name from Account Where isDeleted = true ALL ROWS];
        System.debug(toUnDel);
        Database.undelete(toUnDel);
        
    }
    public static void deleteStudentsWithSecondLetterR(){
        List<Student__c> stud = [Select Student_Name__c from Student__c Where Student_Name__c like '_r%'];
        //System.debug(stud);
        //Database.delete(stud);
        List<Student__c> delStud = [Select Student_Name__c from Student__c Where Student_Name__c like '_r%' AND isDeleted = true ALL ROWS];
        Database.emptyRecycleBin(delStud);
    }
    public static void undeleteStudentsDeletedByDemoUser(Date dateValue1, Date dateValue2){
        List<Student__c> studDelDemo = [Select Student_Name__c from Student__c 
                                        Where LastModifiedDate > :dateValue1 AND LastModifiedDate < :dateValue2 
                                        AND LastModifiedBy.Name = 'Salesforce Demo'
                                       AND isDeleted = true All Rows];
        Database.undelete(studDelDemo,false);
    }
    public static void insertAccountContactRecords(){
        Account namePointingReference = new Account(Company_Email__c = 'testcompany@gmail.com');
        Account parent  = new Account(Name= 'Test Account', Company_Email__c = 'testcompany@gmail.com');
        Contact child1 = new Contact(Account = namePointingReference, LastName = 'Doe');
        Database.insert(new List<sObject>{parent, child1});
    }
    public static List<sObject> insertAndCreateRelatedRecords(){
        List<sObject> res = new List<sObject>();
        Savepoint sp1 = Database.setSavePoint();
        
        try{
            //Account Creation
            List<Account> acc = new List<Account>();
            for(integer i = 1; i<=5; i++){
                acc.add(new Account(Name='New DML Account '+i));
            }
            Database.insert(acc, false);
            
            
            //Contact & Opportunity Creation
            List<Contact> con = new List<Contact>();
            List<Opportunity> opp = new List<Opportunity>();
            
            for(integer i = 1; i<=5; i++){
                Contact a = new Contact(LastName = 'Contact '+i, accountId = acc.get(i-1).Id);
                con.add(a);
                Opportunity o = new Opportunity(Name = 'Opportunity '+i, CloseDate = Date.today(), 
                                                StageName = 'Prospecting', accountId = acc.get(i-1).Id);
                opp.add(o);
            }
            Database.insert(con);
            Database.insert(opp);
            //res.add(con);
            //res.add(opp);
            
            
            //Opportunity Line Item Creation
            List<OpportunityLineItem> oppLI = new List<OpportunityLineItem>();
            
            PriceBook2 pB = [Select Id from PriceBook2 Where Name = 'Standard Price Book'];
            Product2 prod = [Select Id from Product2 Where Name = 'GenWatt Diesel 10kW'];
            PriceBookEntry  priceBE = [Select Id from PricebookEntry Where Pricebook2Id = :pb.Id AND Product2Id = :prod.Id];
            for(Opportunity o: opp){
                OpportunityLineItem oppProd = new OpportunityLineItem(OpportunityId = o.Id ,
                                                                      PricebookEntryId  = priceBe.id, 
                                                                      Quantity = 1, UnitPrice = 100);
                oppLI.add(oppProd);
            }
            //res.add(oppLI);
            Database.insert(oppLI);
        }
        catch(Exception e){
            Database.rollback(sp1);
        }
        return res;
    }
    public static void deleteOpp(){
        List<Account> acc = [Select Name,(Select Id,StageName from Opportunities) from Account];
        List<Account> accWithZeroClose = new List<Account>();
        for(Account a: acc){
            if(a.Opportunities.size() > 2){
                Boolean hasClosedOpp = false;
                for(Opportunity o : a.Opportunities){
                    if(o.StageName == 'Closed Won' || o.StageName == 'Closed Lost'){
                        hasClosedOpp = true;
                        break;
                    }
                }
                if(!hasClosedOpp){
                    accWithZeroClose.add(a);
                }
            }
        }
        Database.delete(accWithZeroClose,false);
        //System.debug(accWithZeroClose);
    }
    public static Integer totalRecordsInObject(String objectName){
        String q = 'Select Count() from '+  objectName;
        Integer a = Database.countQuery(q);
        System.debug(a);
        return a;
    }
    public static void rollbackStudentRecords(List<Student__c> stdTolnsertList){
        	Savepoint sp1 = Database.setSavePoint();
        
            Integer success = 0;
            Integer n = stdTolnsertList.size();
            Database.saveResult[] saveList = Database.insert(stdTolnsertList); 
            for(Database.saveResult s: saveList){
                if(s.isSuccess()){
                    success++;
                }
            }
            if(success/n < 0.80){
                Database.rollback(sp1);
            }
        }
    
}