public class OrderEventHandler {
    public static void handleOrders(List<Order__c> newOrders, Map<Id, Order__c> oldMap, Boolean isInsert) {
        List<Order_Log__c> logs = new List<Order_Log__c>();

        for (Order__c ord : newOrders) {
            String message;

            if (isInsert) {
                message = 'Order Created';
            } else {
                message = 'Order Updated';
            }

            logs.add(new Order_Log__c(
                Order_Name__c = ord.Name,
                Customer_Name__c = ord.Customer_Name__c,
                Amount__c = ord.Amount__c,
                Message__c = message,
                Event_Time__c = System.now()
            ));
        }

        insert logs;
    }
}