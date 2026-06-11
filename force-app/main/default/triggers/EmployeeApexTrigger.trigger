trigger EmployeeApexTrigger on Employee__c 
(before insert, before delete, after insert, after update) {

    if (Trigger.isBefore) {

        if (Trigger.isInsert) {

            
            Set<Id> parentIds = new Set<Id>();

            for (Employee__c e : Trigger.new) {
                if (e.Parent_Employee__c != null) {
                    parentIds.add(e.Parent_Employee__c);
                }
            }

            if (!parentIds.isEmpty()) {

                
                Map<Id, Integer> parentChildCount = new Map<Id, Integer>();

                for (AggregateResult ar : [
                    SELECT Parent_Employee__c parentId, COUNT(Id) childCount
                    FROM Employee__c
                    WHERE Parent_Employee__c IN :parentIds
                    GROUP BY Parent_Employee__c
                ]) {
                    parentChildCount.put(
                        (Id) ar.get('parentId'),
                        (Integer) ar.get('childCount')
                    );
                }

                
                for (Employee__c e : Trigger.new) {

                    if (e.Parent_Employee__c != null) {

                        Integer existingChildren =
                            parentChildCount.containsKey(e.Parent_Employee__c)
                            ? parentChildCount.get(e.Parent_Employee__c)
                            : 0;

                        if (existingChildren >= 1) {
                            e.addError('No more than one child allowed per parent.');
                        }
                    }
                }
            }
        }

        if (Trigger.isDelete) {
            midDAP.deleteScores(Trigger.newMap, Trigger.oldMap);
        }
    }

    if (Trigger.isAfter) {

        if (Trigger.isInsert) {
            midDAP.insertScores(Trigger.newMap);
        }

        if (Trigger.isUpdate) {

            Map<Id, Employee__c> empForReparenting = new Map<Id, Employee__c>();
            Map<Id, Employee__c> empForUpdating = new Map<Id, Employee__c>();

            for (Employee__c e : Trigger.new) {

                Id oldParentId = Trigger.oldMap.get(e.Id).Parent_Employee__c;
                Id newParentId = e.Parent_Employee__c;

                if (oldParentId != newParentId) {
                    empForReparenting.put(e.Id, e);
                } else {
                    empForUpdating.put(e.Id, e);
                }
            }

            midDAP.reparentScores(empForReparenting, Trigger.newMap, Trigger.oldMap);
            midDAP.updateScores(empForUpdating, Trigger.newMap, Trigger.oldMap);
        }
    }
}