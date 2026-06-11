global class MySchedulableClass implements Schedulable {
    global void execute(SchedulableContext sc) {
        
        MyBatchClass batch = new MyBatchClass();
        
        
        
        Database.executeBatch(batch, 2);
    }
}