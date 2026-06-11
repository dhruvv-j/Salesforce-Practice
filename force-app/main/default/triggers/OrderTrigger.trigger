trigger OrderTrigger on Order__c (after insert, after update) {
    //OrderEventHandler.handleOrders(Trigger.new, Trigger.oldMap, Trigger.isInsert);
    List<Order_Event__e> events = new List<Order_Event__e>();

    for (Order__c ord : Trigger.new) {

        String message = Trigger.isInsert ? 'Order Created' : 'Order Updated';

        events.add(new Order_Event__e(
            Order_Name__c = ord.Name,
            Customer_Name__c = ord.Customer_Name__c,
            Amount__c = ord.Amount__c,
            Message__c = message,
            Event_Time__c = System.now()
        ));
    }

    EventBus.publish(events);

}