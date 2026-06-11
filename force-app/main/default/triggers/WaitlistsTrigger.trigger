trigger WaitlistsTrigger on Cyntexa__e (after insert) {
    List<Waitlists__c> wl = new List<Waitlists__c>();
    List<Id> attid = new List<Id>();
    List<Id> eventsId = new List<Id>();
    for(Cyntexa__e e: Trigger.new){
        eventsId.add((Id)e.EventId__c);
        attid.add((Id)e.AttendeeId__c);
    }
    Map<Id, Events__c> events = new Map<Id, Events__c>([Select Id, Registration_Fees__c, Capacity__c, Attendees_Registered__c from Events__c Where Id in :eventsId]);
    Map<Id, Attendee__c> attendee = new Map<Id, Attendee__c>([Select Id, Amount_Limit__c from Attendee__c Where Id in :attid]);
    List<Attendee__c> updAtt = new List<Attendee__c>();
    
    for(Cyntexa__e e: Trigger.new){
        Waitlists__c w = new Waitlists__c(Events__c = (Id)e.EventId__c, Attendee__c = (Id)e.AttendeeId__c, St__c = e.Status__c);
        wl.add(w);
        Events__c ev = events.get((Id)e.EventId__c);
        Attendee__c a = attendee.get((Id)e.AttendeeId__c);
        a.Amount_Limit__c = a.Amount_Limit__c - ev.Registration_Fees__c;
        updAtt.add(a);
    }
    
    System.debug(wl);
    System.debug(updAtt);
    if(!wl.isEmpty() && !updAtt.isEmpty()){
        insert wl;
        try {
            System.debug('Waitlist Record - '+wl);
            //CyntexaHelper.sendPdfEmail(null, wl, 'Waiting');
        } catch (Exception e) {
            System.debug('PE error - '+e.getMessage());
        }
        
        update updAtt;
    }
    
    
}