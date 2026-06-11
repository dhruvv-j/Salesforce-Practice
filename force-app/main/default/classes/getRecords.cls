public class getRecords {
    

    @AuraEnabled
    public static List<Opportunity> getOppsFromValue(String fld, String fldValue){
        String Query = 'Select Id, Name, Type, Account.Name, TotalOpportunityQuantity, CreatedDate,'+fld+' from Opportunity Where '+fld+'=\'' + fldValue + '\'';
        List<Opportunity> oppList = Database.query(Query);
        return oppList;
    }

    @AuraEnabled(cacheable=true)
    public static list<String> getPicklistValues(String fld){
        list<String> op = new List<String>();
        list<SelectOption> options = new list<SelectOption>();
        
        Schema.sObjectType objType = Opportunity.getSObjectType(); 
        
        
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();       
        
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap(); 
        
        list<Schema.PicklistEntry> values =
            fieldMap.get(fld).getDescribe().getPickListValues();
        
        for (Schema.PicklistEntry a : values)
        { 
            op.add(a.getLabel());
            options.add(new SelectOption(a.getLabel(), a.getValue())); 
        }
        return op;
        }
    

    @AuraEnabled(cacheable=true)
    public static list<Account> getAccountForAccounts(){
        return [SELECT Id, Name, NumberOfEmployees, Phone, OwnerId, BillingCity,
       (SELECT Id, Name, NumberOfEmployees, Phone, OwnerId, BillingCity 
        FROM ChildAccounts)
        FROM Account
        WHERE ParentId = NULL];
    }

    @AuraEnabled(Cacheable=true)
    public static list<Account> getAccList(){
        return [SELECT Id, Name, NumberOfEmployees, Phone, BillingCity FROM Account];
    }

    @AuraEnabled
    public static List<Document__c> getValidFromYears(String DocumentType, String Valid){
        Boolean active = (Valid == 'Yes') ? true : false;
        Boolean isValidFilter = (Valid != null && Valid != '');
        Boolean isTypeFilter = (DocumentType != null && DocumentType != '');
        
        if(!isValidFilter && !isTypeFilter){
            return [Select Id, Document_Name__c, Valid_From__c, Valid_To__c, Document_Type__c, Active__c  from Document__c];
        }
        else if(isTypeFilter && !isValidFilter){
            return [Select Id, Document_Name__c, Valid_From__c, Valid_To__c, Document_Type__c, Active__c from Document__c Where Document_Type__c = :DocumentType];
        }
        else if(!isTypeFilter && isValidFilter){
            return [Select Id, Document_Name__c, Valid_From__c, Valid_To__c, Document_Type__c, Active__c from Document__c Where Active__c = :active];
        }
        
        return [Select Id, Document_Name__c, Valid_From__c, Valid_To__c, Document_Type__c, Active__c from Document__c Where Active__c = :active AND Document_Type__c = :DocumentType ];

    }

    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactForPS7(){
        return [
            SELECT Id, Name, Email, LeadSource, AccountId, Account.Name
            FROM Contact
        ];
    }

    @AuraEnabled
    public static void insertOrder(String name, String item, Integer quantity, String orderId){
        Order_Info__c oi = new Order_Info__c(
            Customer_Name__c = name,
            Item__c = item,
            Enter_Quantity__c = quantity,
            Status__c = 'Order Placed',
            Order_Id__c = orderId
        );
        insert oi;
        
    }

    @AuraEnabled
    public static void updateOpp(String stage, List<Id> oppIds){
        List<Opportunity> oppList = [Select Id,Name, StageName from Opportunity Where Id in :oppIds];
        for(Opportunity opp : oppList){
            opp.StageName = stage;
        }
        update oppList;
        
    }

    @AuraEnabled
    public static List<Opportunity> getOpenOpp(){
        List<Opportunity> oppList = [Select Id, Name, StageName, CloseDate from Opportunity Where StageName != 'Closed Won' AND StageName != 'Closed Lost'];
        return oppList;
    }

    @AuraEnabled
    public static List<Opportunity> getFilteredOpp(String sT){
        List<Opportunity> oppList = [Select Id, Name, StageName, CloseDate from Opportunity Where StageName != 'Closed Won' AND StageName != 'Closed Lost' AND (Name like :sT+'%' OR StageName like :sT+'%')];
        return oppList;
    }

    @AuraEnabled(cacheable=true)
    public static List<Case> getCaseRecords(){
        return [Select Id, CaseNumber, Subject, Priority, Status, CreatedDate from Case];
    }

    @AuraEnabled(cacheable=true)
    public static List<AggregateResult> summaryCaseRecords(){
        return [Select Count(Id), Status from Case GROUP BY Status];
    }

    @AuraEnabled(cacheable=true)
    public static Case getCaseDetails(String caseId){
        return [Select Id, CaseNumber, Subject, Description, Priority, Status, CreatedDate from Case where CaseNumber = :caseId LIMIT 1];
    }
    

    @AuraEnabled(cacheable=true)
    public static List<Contact> getContact(List<Id> accountIds){
        if(accountIds.isEmpty() || accountIds == null){
            return new List<Contact>();
        }
        return [Select Name, Phone, Email, Account.Name from Contact Where AccountId IN :accountIds];
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> recordAcc(){
        List<Account> accList = [Select  Name, Phone, Industry from Account];
        return accList;
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> records(String searchName){
        List<Account> accList = [Select Id, Name, NumberOfEmployees from Account Where Name like :searchName+'%'];
        return accList;
    }
}