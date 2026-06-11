public class QueryAssignment {
    public static List<AggregateResult> getClosedOpportunitySumByFiscalYear(){
        //User currentUser = [SELECT Id, Name from USER WHERE Id = :UserInfo.getUserId()];
        
        List<AggregateResult> agr = [SELECT FISCAL_YEAR(CloseDate) FY,SUM(Amount) from Opportunity 
                                 	 WHERE StageName = 'Closed Won' AND OwnerId = :UserInfo.getUserId()
                                	 GROUP BY FISCAL_YEAR(CloseDate)];
        System.debug(agr);
        
        return agr;
    }
    public static List<Opportunity> fetchOpportunitiesBetweenDates(Date firstDate,Date secondDate){
		List<Opportunity> opp = [SELECT Name, Amount from Opportunity 
                                 WHERE Owner.Name = 'Saurman D’souza' AND CloseDate > :firstDate AND CloseDate < :secondDate];
        System.debug(opp);
        return opp;
        
    }
    public static List<Account> fetchAccountsWithRelatedData(){
        List<Account> acc = [Select Id, Name, (Select Id from Contacts),(Select Id from Opportunities) from Account Where Name LIKE 'B%'];
        System.debug(acc);
        return acc;
    }
    public static List<Opportunity> fetchRelatedDataForOpportunity(){
        List<Opportunity> opp = [Select Id, Name, Account.Name, (Select Id from OpportunityContactRoles) 
                                 from Opportunity Where Name LIKE '%A'];
        System.debug(opp);
        return opp;
    }
    public static List<List<sObject>> fetchTestOpportunityRecords(){
        	List<List<sObject>> accOpp= [Find 'Test' IN ALL FIELDS 
                                   Returning 
                                   Account(Id), 
                                   Opportunity(Id, CloseDate 
                                               Where CloseDate = THIS_FISCAL_YEAR AND 
                                               		 OwnerId = :UserInfo.getUserId())
                                  ];
        System.debug(accOpp);
        return accOpp;
    }
    public static void setOppContactNotesRelatedToAccount(){
        Map<Id, List<Opportunity>> opportunitiesRelatedToAccountMap  = new Map<Id, List<Opportunity>>(); 
		Map<Id, List<Contact>> contactsRelatedToAccountMap = new Map<Id, List<Contact>>();
		List<Account> acc = [Select Id, Name, (Select Id from Contacts),(Select Id from Opportunities) from Account Where Name LIKE 'B%'];
        
        for(Account a: acc){
            opportunitiesRelatedToAccountMap.put(a.Id, a.Opportunities);
            contactsRelatedToAccountMap.put(a.Id, a.Contacts);
        }
        System.debug(opportunitiesRelatedToAccountMap);
        System.debug(contactsRelatedToAccountMap);
    }
    public static List<AggregateResult> totalStudentsOfEachBatch(){
        List<AggregateResult> batch = [Select COUNT(ID), Batch_of_Student__c 
                                       from Student_in_Batch__c 
                                       GROUP BY Batch_of_Student__c];
        System.debug(batch);
        return batch;
    }
    public static List<AggregateResult> sortedListOfStudentWithAvgRating(){
        List<AggregateResult> agr = [Select Avg(Rating_out_of_10__c), MIN(Rating_of_Student__r.Name)  
                                     from Rating__c 
                                     GROUP BY Rating_of_Student__c];
        System.debug(agr);
        agr.sort();
        return agr;
    }
    public static List<Student__c> getStudentsStartWithAA(){
        List<Student__c> stud = [Select Student_Name__c from Student__c Where Student_Name__c like 'aa%'];
        System.debug(stud);
        return stud;
    }
    public static List<Batch__c> getBatchesWithCourseAndFaculty(){
        List<Batch__c> batch = [SELECT Name, Course__r.Name, Course__r.Faculty_Name__r.Name 
                                FROM Batch__c];
        for(Batch__c b: batch){
            System.debug(b.Name);
            System.debug(b.Course__r.Name);
            System.debug(b.Course__r.Faculty_Name__r.Name);
        }
        //System.debug(batch);
        return batch;
    }
    public static List<AggregateResult> getDiscreteStudentsCount(){
        List<AggregateResult> countDistinct = [SELECT COUNT_DISTINCT(Student_Name__c) 
                                               FROM Student__c
											  ];
        
        System.debug(countDistinct);
        return countDistinct;
    }
    public static List<Student__c> getSortedStudentsOver25(){
        List<Student__c> stud = [Select Id from Student__c 
                            Where Student_DOB__c < :Date.today().addYears(-25)
                           ORDER BY Student_DOB__c ASC];
        System.debug(stud);
        return stud;
    }
    public static List<Student_in_Batch__c> getRecordsWithNameTesting(){
        List<Student_in_Batch__c> sinb = [SELECT Student_Enrolled_in_Batch__r.Student_Name__c, Batch_of_Student__r.Course__r.Name  FROM Student_in_Batch__c 
                                          Where Batch_of_Student__r.Course__r.Name Like '%Testing%'AND Student_Enrolled_in_Batch__r.Student_Name__c Like '%Testing%'];
    	System.debug(sinb);
        return sinb;
    }
    public static List<Student__c> getStudentPresentInList() { 
        List<String> names = new List<String>{'John', 'Jack', 'Will', 'David'};
		List<Student__c> stud = [Select Student_Name__c,  Registration_Date__c 
                                from Student__c 
                                Where  Registration_Date__c = THIS_QUARTER AND Student_Name__c IN :names];
		System.debug(stud);
		return stud;
	}
    public static List<String> getStudentCourseFacultyNameList(){
       List<Student_in_Batch__c>  sinb = [Select Student_Enrolled_in_Batch__r.Student_Name__c, Batch_of_Student__r.Course__r.Name, Batch_of_Student__r.Course__r.Faculty_Name__r.Name 
                                          from Student_in_Batch__c
                                         Where Student_Enrolled_in_Batch__r.Student_Name__c Like 'Kri%' AND 
                                         Batch_of_Student__r.Course__r.Faculty_Name__r.Name Like 'Kri%' AND
                                          Batch_of_Student__r.Course__r.Name != 'Php'
                                         ];
        List<String> res = new List<String>();
        for(Student_in_Batch__c s: sinb){
            String str = s.Student_Enrolled_in_Batch__r.Student_Name__c;
            str +=('-'+ s.Batch_of_Student__r.Course__r.Name);
            str +=('-'+ s.Batch_of_Student__r.Course__r.Faculty_Name__r.Name);
            res.add(str);
            
        }
        System.debug(res);
        return res;
    }
    public static List<Student__c> getStudentsBasedOnCourseAndFee(String courseName, Integer fee1, Integer fee2){
        List<Student__c> stud = [Select Course_Opted__c, Fee_Deposite__c
                                from Student__c 
                                Where Course_Opted__c = :courseName AND Fee_Deposite__c > :fee1 AND Fee_Deposite__c < :fee2];
        System.debug(stud);
        return stud;
    }
}