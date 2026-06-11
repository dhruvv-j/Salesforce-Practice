global class tet3Scheduler_class implements Schedulable{
    Meeting__c setMeet = new Meeting__c();
    public tet3Scheduler_class(Meeting__c getMeet){
        setMeet = getMeet;
    }

    global void execute(SchedulableContext SC){
        List<Meeting__c> meet = new List<Meeting__c>();
        meet.add(setMeet);
        tet3BatchClass b1 = new  tet3BatchClass(meet);
        database.executeBatch(b1);
    }
}