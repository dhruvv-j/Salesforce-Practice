public  class CyntexaHelper {
    public static void decreaseAmount(List<Registration__c> reg){
        System.debug('decreaseAmount Triggered ');
        System.debug('Called');
        List<Id> attId = new List<Id>();
        List<Id> eventsId = new List<Id>();
        for(Registration__c r: reg){
            attId.add(r.Attendee__c);
            eventsId.add(r.Events__c);
        }
        Map<Id, Events__c> events = new Map<Id, Events__c>([Select Id, Registration_Fees__c from Events__c Where Id in :eventsId]);
        Map<Id, Attendee__c> attendee = new Map<Id, Attendee__c>([Select Id, Amount_Limit__c from Attendee__c Where Id in :attid]);
        List<Attendee__c> updAtt = new List<Attendee__c>();

        for(Registration__c r: reg){
            Attendee__c a = attendee.get(r.Attendee__c);
            Events__c e = events.get(r.Events__c);
            if(a.Amount_Limit__c - e.Registration_Fees__c >= 0){
                a.Amount_Limit__c = a.Amount_Limit__c - e.Registration_Fees__c;
                updAtt.add(a);
            }else if(!r.Paid__c){
                r.addError('You have insufficient balance');
            }
        }
        Database.update(updAtt, false);
        //sendPdfEmail(reg, null, 'Register');
        
        
    }
    public static void sendPdfEmail(List<Registration__c> reg, List<Waitlists__c> wl, String type){
        System.debug('sendPdfEmail Triggered ');
        
        List<Id> attId = new List<Id>();
        List<Id> eventsId = new List<Id>();
        
        if(wl != null){
            for(Waitlists__c w: wl){
                attId.add(w.Attendee__c);
                eventsId.add(w.Events__c);
            }
        }else if(reg != null){
            for(Registration__c r: reg){
                attId.add(r.Attendee__c);
                eventsId.add(r.Events__c);
            }
        }
        
        
        Map<Id, Events__c> events = new Map<Id, Events__c>([Select Id, Registration_Fees__c, Event_Name__c from Events__c Where Id in :eventsId]);
        Map<Id, Attendee__c> attendee = new Map<Id, Attendee__c>([Select Id, Amount_Limit__c, Name__c, Email__c from Attendee__c Where Id in :attid]);
        List<Attendee__c> updAtt = new List<Attendee__c>();
		List<ContentVersion> cvs = new List<ContentVersion>();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
        switch on type {
            when 'Register' {
                try{
                    for(Registration__c r: reg){
                        Attendee__c a = attendee.get(r.Attendee__c);
                        Events__c e = events.get(r.Events__c);
                        String htmlContent = '<html><body>Hi '+ a.Name__c +',<br><p>Here are the details of your recent subscription:-</p><br>Event Name:- '+e.Event_Name__c+'<br>Status:- '+ r.Status__c +'<br>Balance Amount:- '+a.Amount_Limit__c+'<br><br>Regards</body></html>';
                        Blob pdfBlob = Blob.toPdf(htmlContent);
                        ContentVersion cv=new ContentVersion();
                        cv.Title ='Confirmation.pdf';
                        cv.PathOnClient='Confirmation.pdf';
                        cv.versionData = pdfBlob;
                        cv.isMajorVersion = true;
                        cv.FirstPublishLocationId = r.Id; // Dont use HardCoded Id 
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setSubject('Congratulations!! Registration Successfull');
                        email.setToAddresses(new String[] {''+a.Email__c});
                        email.setHtmlBody(htmlContent);
                        List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
                        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                        efa.setFileName(cv.Title);
                        efa.setBody(cv.versionData);
                        attachments.add(efa);
                        cvs.add(cv);
                        email.setFileAttachments(attachments);
                        emails.add(email);
                    }
                    Database.insert(cvs, false);
                    Messaging.sendEmail(emails);
                }
                catch(Exception e){
                    System.debug('Email PDF Error - '+e.getMessage());
                }
            }
            when 'Cancelled' {
                try{
                    for(Registration__c r: reg){
                        Attendee__c a = attendee.get(r.Attendee__c);
                        Events__c e = events.get(r.Events__c);
                        String htmlContent = '<html><body>Hi '+ a.Name__c +',<br><p>You have successfully cancelled the subscription:-</p><br>Event Name:- '+e.Event_Name__c+'<br>Status:- '+ r.Status__c +'<br>Balance Amount:- '+a.Amount_Limit__c+'<br><br>Regards</body></html>';
                        Blob pdfBlob = Blob.toPdf(htmlContent);
                        ContentVersion cv=new ContentVersion();
                        cv.Title ='Cancelled.pdf';
                        cv.PathOnClient='Cancelled.pdf';
                        cv.versionData = pdfBlob;
                        cv.isMajorVersion = true;
                        cv.FirstPublishLocationId = r.Id; // Dont use HardCoded Id 
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setSubject('Afsoos!! Registration Cancelled');
                        email.setToAddresses(new String[] {''+a.Email__c});
                        email.setHtmlBody(htmlContent);
                        List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
                        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                        efa.setFileName(cv.Title);
                        efa.setBody(cv.versionData);
                        attachments.add(efa);
                        cvs.add(cv);
                        email.setFileAttachments(attachments);
                        emails.add(email);
                    }
                    Database.insert(cvs, false);
                    Messaging.sendEmail(emails);
                }
                catch(Exception e){
                    System.debug('Email PDF Error - '+e.getMessage());
                }
            }
            when 'Waiting'{
                System.debug('Waitingg - '+ wl);
                try{
                    for(Waitlists__c r: wl){
                        Attendee__c a = attendee.get(r.Attendee__c);
                        Events__c e = events.get(r.Events__c);
                        System.debug(a + ' -- '+e);
                        String htmlContent = '<html><body>Hi '+ a.Name__c +',<br><p>You have been Waitlisted:-</p><br>Event Name:- '+e.Event_Name__c+'<br>Status:- '+ r.St__c +'<br>Balance Amount:- '+a.Amount_Limit__c+'<br><br>Regards</body></html>';
                        System.debug('html Content = ' + htmlContent);
                        Blob pdfBlob = Blob.toPdf(htmlContent);
                        ContentVersion cv=new ContentVersion();
                        cv.Title ='Awaited.pdf';
                        cv.PathOnClient='Awaited.pdf';
                        cv.versionData = pdfBlob;
                        cv.isMajorVersion = true;
                        cv.FirstPublishLocationId = r.Id; // Dont use HardCoded Id 
                        System.debug('waitlist id - '+ r.Id);
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setSubject('Registration Awaited');
                        email.setToAddresses(new String[] {''+a.Email__c});
                        email.setHtmlBody(htmlContent);
                        List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();
                        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                        efa.setFileName(cv.Title);
                        efa.setBody(cv.versionData);
                        attachments.add(efa);
                        cvs.add(cv);
                        email.setFileAttachments(attachments);
                        emails.add(email);
                    }
                    Database.insert(cvs, false);
                    List<Messaging.SendEmailResult> results = Messaging.sendEmail(emails);
                    System.debug(results.size());
                    System.debug(results[0].success);       
                    System.debug(results[0].getErrors().size());
                    System.assertEquals(1, results.size());
                    System.assertEquals(true, results[0].success);
                }
                catch(Exception e){
                    System.debug('Email PDF Error - '+e.getMessage() + e.getCause() + e.getLineNumber());
                }
            }
        }
        
    }

	 
     public static void limitReached(List<Registration__c> reg){
        System.debug('limitReached Triggered ');
         System.debug('wl');
        boolean first = false;
        boolean second = false;
         
        List<Id> eventsId = new List<Id>();
        List<Id> attId = new List<Id>();
        for(Registration__c r: reg){
            attId.add(r.Attendee__c);
            eventsId.add(r.Events__c);
        }
        Map<Id, Events__c> events = new Map<Id, Events__c>([Select Id, Registration_Fees__c, Capacity__c, Attendees_Registered__c from Events__c Where Id in :eventsId]);
        Map<Id, Attendee__c> attendee = new Map<Id, Attendee__c>([Select Id, Amount_Limit__c from Attendee__c Where Id in :attid]);
        List<Attendee__c> updAtt = new List<Attendee__c>();

        for(Registration__c r: reg){
            Attendee__c a = attendee.get(r.Attendee__c);
            Events__c e = events.get(r.Events__c);
            if(a.Amount_Limit__c - e.Registration_Fees__c >= 0){
                System.debug('No Error');
                a.Amount_Limit__c = a.Amount_Limit__c - e.Registration_Fees__c;
                updAtt.add(a);
            }else{
                //r.addError('You have insufficient balance');
                first = true;
            }
        }
        
        
         
        List<Waitlists__c> wl = new List<Waitlists__c>();
		List<Cyntexa__e> cynEvents = new List<Cyntexa__e>();
        
        for(Registration__c r: reg){
            Events__c e = events.get(r.Events__c);
            if(e.Attendees_Registered__c + 1 > e.Capacity__c){
                second = true;
                cynEvents.add(new Cyntexa__e(AttendeeId__c = r.Attendee__c, EventId__c = e.Id, Status__c = 'Waiting'));
                //Waitlists__c w = new Waitlists__c(Events__c = e.Id, Attendee__c = r.Attendee__c, St__c = 'Waiting');
                //wl.add(w);
            }
        }
        System.debug(cynEvents);
        System.debug(first+''+second);
         /*try{
             //Database.insert(wl, false);
             insertWaiting(wl);
         }catch(Exception e){
             System.debug('error - '+e);
         }*/
         if(!first && second){
			//Database.update(updAtt, false);
			EventBus.publish(cynEvents);
            System.debug('published'); 
         }
         for(Registration__c r: reg){
             Events__c e = events.get(r.Events__c);
             if(first && second && !r.Paid__c){
                 r.addError('You have insufficient balance');
             }else if(!first && second){
                r.addError('You can not register for this event. You have been added to the waiting list.');
             }
             
         }
    }
    


    public static void statusUpdate(List<Registration__c> reg, Map<Id, Registration__c> oldmap){
        System.debug('called statusUpdate');
        List<Waitlists__c> wList = [Select Id, Events__c, Attendee__c, St__c from  Waitlists__c Where St__c = 'Waiting'];
        Map<Id, List<Waitlists__c>> eventMap = new Map<Id, List<Waitlists__c>>();
        System.debug('statusUpdate list - '+wList);
        
        
        for(Waitlists__c w: wList){
            if(!eventMap.containsKey(w.Events__c)){
                eventMap.put(w.Events__c, new List<Waitlists__c>());
                eventMap.get(w.Events__c).add(w);
            }else{
                eventMap.get(w.Events__c).add(w);
            }
        }
        System.debug('statusUpdate Map - '+eventMap);
        
        Map<Id, Waitlists__c> wl = new Map<Id, Waitlists__c>([Select Id, Events__c, Attendee__c, St__c from  Waitlists__c]);
        List<Waitlists__c> wlUpd = new List<Waitlists__c>();
        List<Registration__c> regi = new List<Registration__c>();
        
        
        Set<Id> regId = new Set<Id>(oldmap.keySet());
        for(Registration__c r: reg){
            if(oldmap.get(r.Id).Status__c == 'Registered' && r.Status__c == 'Cancelled'){
                if(!eventMap.get(r.Events__c).isEmpty()){
                    Waitlists__c w = eventMap.get(r.Events__c).get(0);
                    w.St__c = 'Confirmed';
                    wlUpd.add(w);
                    Registration__c re = new Registration__c(Events__c = w.Events__c, Attendee__c = w.Attendee__c, Status__c = 'Registered', Paid__c = true);
                    regi.add(re);
                    
                }
            }
        }
        System.debug(wlUpd);
        System.debug(regi);
        if(!wlUpd.isEmpty() && !regi.isEmpty()){
            try{
                update wlUpd;
                
                insert regi;
                //sendPdfEmail(reg, null, 'Cancelled');
                //sendPdfEmail(regi, null, 'Registration');
            }catch(Exception e){
                System.debug('Status Updat EmailPDF Error - '+e.getMessage());
            }
        }
        

    }

    public static void validate(List<Registration__c> reg){
        boolean first = false;
        boolean second = false;
         
        List<Id> eventsId = new List<Id>();
        List<Id> attId = new List<Id>();
        for(Registration__c r: reg){
            attId.add(r.Attendee__c);
            eventsId.add(r.Events__c);
        }
        Map<Id, Events__c> events = new Map<Id, Events__c>([Select Id, Registration_Fees__c, Capacity__c, Attendees_Registered__c from Events__c Where Id in :eventsId]);
        Map<Id, Attendee__c> attendee = new Map<Id, Attendee__c>([Select Id, Amount_Limit__c from Attendee__c Where Id in :attid]);
        List<Attendee__c> updAtt = new List<Attendee__c>();

        for(Registration__c r: reg){
            Attendee__c a = attendee.get(r.Attendee__c);
            Events__c e = events.get(r.Events__c);
            if(a.Amount_Limit__c - e.Registration_Fees__c >= 0){
                System.debug('No Error');
                a.Amount_Limit__c = a.Amount_Limit__c - e.Registration_Fees__c;
                updAtt.add(a);
            }else{
                first = true;
            }
        }

        List<Waitlists__c> wl = new List<Waitlists__c>();
		List<Cyntexa__e> cynEvents = new List<Cyntexa__e>();
        
        for(Registration__c r: reg){
            Events__c e = events.get(r.Events__c);
            if(e.Attendees_Registered__c + 1 > e.Capacity__c){
                second = true;
                cynEvents.add(new Cyntexa__e(AttendeeId__c = r.Attendee__c, EventId__c = e.Id, Status__c = 'Waiting'));
            }
        }
        
    }
}