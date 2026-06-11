public class saveAccRecords {
    @AuraEnabled
    public static String saveRecords(String Name, Integer NumberOfEmployees) {
        Account acc = new Account(Name = Name, NumberOfEmployees = NumberOfEmployees);
        Database.SaveResult sr = Database.insert(acc);
        if(sr.isSuccess()){
            return sr.getId();
        }
        else{
            return 'Record Insertion Failed';
        }
    }
}