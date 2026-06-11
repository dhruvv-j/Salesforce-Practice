public with sharing class OrderDashboardController {

    @AuraEnabled(cacheable=true)
    public static List<Order_Log__c> getOrderLogs() {
        return [
            SELECT Id, Order_Name__c, Customer_Name__c, Amount__c, Message__c, Event_Time__c
            FROM Order_Log__c
            ORDER BY Event_Time__c DESC
            LIMIT 50
        ];
    }
}