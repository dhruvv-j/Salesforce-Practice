public class midDAP {

    public static void insertScores(Map<Id, Employee__c> nmap){

        List<Id> parentToUpdate = new List<Id>();

        for(Employee__c emp : nmap.values()){
            if(emp.Parent_Employee__c != null){
                parentToUpdate.add(emp.Parent_Employee__c);
            }
        }

        List<Employee__c> parents = [
            SELECT Id, Max_BA_Score__c, Max_DEV_Score__c,
                   SUM_BA_Score__c, SUM_DEV_Score__c
            FROM Employee__c
            WHERE Id IN :parentToUpdate
        ];

        Map<Id, Employee__c> parentMap = new Map<Id,Employee__c>(parents);

        for(Employee__c emp : nmap.values()){

            if(emp.Parent_Employee__c == null) continue;

            Id parentId = emp.Parent_Employee__c;

            if(!parentMap.containsKey(parentId)) continue;

            if(emp.RecordTypeId == '012fj000004ROITAA4'){
                parentMap.get(parentId).Max_BA_Score__c = emp.BA_Score__c;
                parentMap.get(parentId).SUM_BA_Score__c = emp.BA_Score__c;
                parentMap.get(parentId).Max_DEV_Score__c = 0;
                parentMap.get(parentId).SUM_DEV_Score__c = 0;
            }else{
                parentMap.get(parentId).Max_DEV_Score__c = emp.DEV_Score__c;
                parentMap.get(parentId).SUM_DEV_Score__c = emp.DEV_Score__c;
                parentMap.get(parentId).Max_BA_Score__c = 0;
                parentMap.get(parentId).SUM_BA_Score__c = 0;
            }
        }

        if(!parents.isEmpty()){
            update parents;
        }
    }



    public static void updateScores(Map<Id, Employee__c> empToUpd,
                                    Map<Id, Employee__c> nmap,
                                    Map<Id, Employee__c> omap){

        List<Id> parentToUpdate = new List<Id>();

        for(Employee__c emp : empToUpd.values()){
            if(emp.Parent_Employee__c != null){
                parentToUpdate.add(emp.Parent_Employee__c);
            }
        }

        List<Employee__c> parents = [
            SELECT Id, Max_BA_Score__c, Max_DEV_Score__c,
                   SUM_BA_Score__c, SUM_DEV_Score__c
            FROM Employee__c
            WHERE Id IN :parentToUpdate
        ];

        Map<Id, Employee__c> parentMap = new Map<Id,Employee__c>(parents);

        for(Employee__c emp : empToUpd.values()){

            Id parentId = emp.Parent_Employee__c;
            if(parentId == null || !parentMap.containsKey(parentId)) continue;

            if(emp.RecordTypeId == '012fj000004ROITAA4'){
                parentMap.get(parentId).Max_BA_Score__c = Math.max(nmap.get(emp.id).Max_BA_Score__c, nmap.get(emp.id).BA_Score__c);
				parentMap.get(parentId).SUM_BA_Score__c = nmap.get(emp.id).BA_Score__c + nmap.get(emp.id).SUM_BA_Score__c;
                parentMap.get(parentId).Max_DEV_Score__c = nmap.get(emp.id).Max_DEV_Score__c;
				parentMap.get(parentId).SUM_DEV_Score__c = nmap.get(emp.id).SUM_DEV_Score__c;
            }else{
                parentMap.get(parentId).Max_DEV_Score__c = Math.max(nmap.get(emp.id).Max_DEV_Score__c, nmap.get(emp.id).DEV_Score__c);
				parentMap.get(parentId).SUM_DEV_Score__c = nmap.get(emp.id).DEV_Score__c + nmap.get(emp.id).SUM_DEV_Score__c;
                 parentMap.get(parentId).Max_BA_Score__c = nmap.get(emp.id).Max_BA_Score__c;
				parentMap.get(parentId).SUM_BA_Score__c =  nmap.get(emp.id).SUM_BA_Score__c;
            }
        }

        if(!parents.isEmpty()){
            update parents;
        }
    }



    public static void deleteScores(Map<Id, Employee__c> nmap,
                                    Map<Id, Employee__c> omap){

        List<Id> parentToUpdate = new List<Id>();

        for(Employee__c emp : omap.values()){
            if(emp.Parent_Employee__c != null){
                parentToUpdate.add(emp.Parent_Employee__c);
            }
        }

        List<Employee__c> parents = [
            SELECT Id, Max_BA_Score__c, Max_DEV_Score__c,
                   SUM_BA_Score__c, SUM_DEV_Score__c
            FROM Employee__c
            WHERE Id IN :parentToUpdate
        ];

        for(Employee__c parent : parents){
            parent.Max_BA_Score__c = 0;
            parent.SUM_BA_Score__c = 0;
            parent.Max_DEV_Score__c = 0;
            parent.SUM_DEV_Score__c = 0;
        }

        if(!parents.isEmpty()){
            update parents;
        }
    }



    public static void reparentScores(Map<Id, Employee__c> empToRep,
                                      Map<Id, Employee__c> nmap,
                                      Map<Id, Employee__c> omap){

        Set<Id> oldParentIds = new Set<Id>();
        Set<Id> newParentIds = new Set<Id>();

        for(Id empId : empToRep.keySet()){
            if(omap.get(empId).Parent_Employee__c != null){
                oldParentIds.add(omap.get(empId).Parent_Employee__c);
            }
            if(nmap.get(empId).Parent_Employee__c != null){
                newParentIds.add(nmap.get(empId).Parent_Employee__c);
            }
        }

        List<Employee__c> oldParents = [
            SELECT Id, Max_BA_Score__c, Max_DEV_Score__c,
                   SUM_BA_Score__c, SUM_DEV_Score__c
            FROM Employee__c
            WHERE Id IN :oldParentIds
        ];

        List<Employee__c> newParents = [
            SELECT Id, Max_BA_Score__c, Max_DEV_Score__c,
                   SUM_BA_Score__c, SUM_DEV_Score__c
            FROM Employee__c
            WHERE Id IN :newParentIds
        ];

        Map<Id, Employee__c> newParentMap = new Map<Id,Employee__c>(newParents);

        for(Employee__c parent : oldParents){
            parent.Max_BA_Score__c = 0;
            parent.SUM_BA_Score__c = 0;
            parent.Max_DEV_Score__c = 0;
            parent.SUM_DEV_Score__c = 0;
        }
		
		for(Employee__c emp : empToRep.values()){

            Id parentId = emp.Parent_Employee__c;
            if(parentId == null || !newParentMap.containsKey(parentId)) continue;

            if(emp.RecordTypeId == '012fj000004ROITAA4'){
                newParentMap.get(parentId).Max_BA_Score__c = Math.max(nmap.get(emp.id).Max_BA_Score__c, nmap.get(emp.id).BA_Score__c);
				newParentMap.get(parentId).SUM_BA_Score__c = nmap.get(emp.id).BA_Score__c + nmap.get(emp.id).SUM_BA_Score__c;
                newParentMap.get(parentId).Max_DEV_Score__c = nmap.get(emp.id).Max_DEV_Score__c;
				newParentMap.get(parentId).SUM_DEV_Score__c = nmap.get(emp.id).SUM_DEV_Score__c;
            }else{
                newParentMap.get(parentId).Max_DEV_Score__c = Math.max(nmap.get(emp.id).Max_DEV_Score__c, nmap.get(emp.id).DEV_Score__c);
				newParentMap.get(parentId).SUM_DEV_Score__c = nmap.get(emp.id).DEV_Score__c + nmap.get(emp.id).SUM_DEV_Score__c;
                 newParentMap.get(parentId).Max_BA_Score__c = nmap.get(emp.id).Max_BA_Score__c;
				newParentMap.get(parentId).SUM_BA_Score__c =  nmap.get(emp.id).SUM_BA_Score__c;
            }
        }                                          
        

        if(!oldParents.isEmpty()) update oldParents;
        if(!newParents.isEmpty()) update newParents;
    }
}