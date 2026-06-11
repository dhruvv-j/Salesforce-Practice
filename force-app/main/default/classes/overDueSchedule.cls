global class overDueSchedule implements Schedulable{
    global static void execute(SchedulableContext sc){
        overDueBatchClass od = new overDueBatchClass();
        Database.executeBatch(od);
    }
}