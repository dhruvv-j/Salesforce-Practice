trigger StudentAPITrigger on Student__c (after insert) {
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            List<Student__c> stud = Trigger.new;
            for(Student__c std: stud){
                sendMessageToStudent.myMethod(std.Student_Name__c, std.Student_Phone__c, std.Student_Email__c);
                sendMessageToStudent.getLocation(std.IP_Address__c, std.ID);
            }
        }
    }
}