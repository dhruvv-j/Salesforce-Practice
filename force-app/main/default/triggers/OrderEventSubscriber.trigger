trigger OrderEventSubscriber on Order_Event__e (after insert) {
    List<Order_Log__c> logs = new List<Order_Log__c>();

    for (Order_Event__e evt : Trigger.New) {
        logs.add(new Order_Log__c(
            Order_Name__c = evt.Order_Name__c,
            Customer_Name__c = evt.Customer_Name__c,
            Amount__c = evt.Amount__c,
            Message__c = evt.Message__c,
            Event_Time__c = evt.Event_Time__c
        ));
    }

    if (!logs.isEmpty()) {
        insert logs;
    }
}