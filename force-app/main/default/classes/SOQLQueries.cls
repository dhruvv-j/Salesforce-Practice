public class SOQLQueries {
    public static void myMethod(){
        AggregateResult ar1 = [select SUM(Amount) from Opportunity];
       // Integer ar2 = Integer.valueOf([select SUM(Amount) from Opportunity].get(0).get('totalAmount'));
         List<AggregateResult> ar3 = [select Stagename from Opportunity GROUP BY Stagename];
        
        List<Account> acc = [Select Name, NumberOfEmployees, (Select lastName, Phone from Contacts) from Account];
        System.debug(acc);
        for (Account a : acc) {
            System.debug('Account: ' + a.Name);
        
            if (a.Contacts != null) {
                System.debug('Contact count: ' + a.Contacts.size());
        
                for (Contact c : a.Contacts) {
                    System.debug('  Contact: ' + c.LastName + ' ' + c.Phone);
                }
            } else {
                System.debug('Contacts list is null');
            }
		}

    }
}