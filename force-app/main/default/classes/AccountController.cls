public class AccountController{
   
    @AuraEnabled
    public  static string createAccount(string name, Integer noe){
            Account acc = new Account();
            acc.Name = name;
            acc.NumberOfEmployees = noe;
            insert acc;
            return acc.Id;
    }

  
     @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getAccountHierarchy() {
        
        List<Account> accounts = [
            SELECT Id, Name, ParentId, NumberOfEmployees, Phone, BillingCity, Owner.Name
            FROM Account
            ORDER BY Name
        ];

        // Map of Id → node
        Map<Id, Map<String, Object>> accountMap = new Map<Id, Map<String, Object>>();
        List<Map<String, Object>> roots = new List<Map<String, Object>>();

        // Step 1: Create all nodes
        for (Account acc : accounts) {
            Map<String, Object> node = new Map<String, Object>{
                'id' => acc.Id,
                'name' => acc.Name,
                'employees' => acc.NumberOfEmployees,
                'phone' => acc.Phone,
                'owner' => acc.Owner.Name,
                'city' => acc.BillingCity,
                '_children' => new List<Map<String, Object>>() // important!
            };
            accountMap.put(acc.Id, node);
        }

        // Step 2: Build hierarchy
        for (Account acc : accounts) {
            if (acc.ParentId != null && accountMap.containsKey(acc.ParentId)) {
                Map<String, Object> parent = accountMap.get(acc.ParentId);
                List<Map<String, Object>> children =
                    (List<Map<String, Object>>) parent.get('_children');
                children.add(accountMap.get(acc.Id));
            } else {
                roots.add(accountMap.get(acc.Id));
            }
        }

        return roots;
    }
    
}