public class tet3MeetingVendor {
    public static void preventMeeting(List<Vendor_Meeting__c> vm){
        System.debug('Called prevent Meeting');
        List<Id> meetings = new List<Id>();
        List<Id> vendors = new List<Id>();
        
        for(Vendor_Meeting__c vms: vm){
            meetings.add(vms.Meeting__c);
            vendors.add(vms.Vendor__c);
        }

        Map<Id, Meeting__c> meetMap= new Map<Id, Meeting__c>([SELECT Id, Date__c, Start_Time__c,End_Time__c FROM Meeting__c Where Id in :meetings]);
        Map<Id, Account> vendorMap= new Map<Id, Account>([SELECT Id, Phone FROM Account Where Id in :vendors]);

        List<Vendor_Meeting__c> existingMeetings = [SELECT Id, Vendor__c, Meeting__c FROM Vendor_Meeting__c Where Vendor__c in :vendors]; //GROUP BY Vendor__c
        
        List<Id> oldmeetings = new List<Id>();
        List<Id> oldvendors = new List<Id>();
        
        for(Vendor_Meeting__c vms: existingMeetings){
            oldmeetings.add(vms.Meeting__c);
            oldvendors.add(vms.Vendor__c);
        }

        Map<Id, Meeting__c> oldmeetMap= new Map<Id, Meeting__c>([SELECT Id, Date__c, Start_Time__c,End_Time__c FROM Meeting__c Where Id in :oldmeetings]);
        Map<Id, Account> oldvendorMap= new Map<Id, Account>([SELECT Id, Phone FROM Account Where Id in :oldvendors]);

        for(Vendor_Meeting__c v: vm){
            Account a = vendorMap.get(v.Vendor__c);
            Meeting__c m = meetMap.get(v.Meeting__c);
            System.debug(a.Phone+'---'+m);
            for(Vendor_Meeting__c old: existingMeetings){
                System.debug(old);
                if(a.Id == old.Vendor__c){
                    Account ac = oldvendorMap.get(old.Vendor__c);
                    Meeting__c me = oldmeetMap.get(old.Meeting__c);
                    System.debug(ac+'---'+me);
                    System.debug(m.Start_Time__c+'-'+m.End_Time__c+'-'+me.Start_Time__c+'-'+me.End_Time__c+'-'+m.Date__c+'-'+me.Date__c);
                    System.debug((m.Start_Time__c > me.Start_Time__c && m.Start_Time__c < me.End_Time__c && m.Date__c == me.Date__c));
                    System.debug((m.End_Time__c > me.Start_Time__c && m.End_Time__c < me.End_Time__c && m.Date__c == me.Date__c));
                    System.debug((me.Start_Time__c > m.Start_Time__c && me.Start_Time__c < m.End_Time__c && m.Date__c == me.Date__c));
                    System.debug((me.End_Time__c > m.Start_Time__c && me.End_Time__c < m.End_Time__c && m.Date__c == me.Date__c));
                    if((m.Start_Time__c > me.Start_Time__c && m.Start_Time__c < me.End_Time__c && m.Date__c == me.Date__c) || (m.End_Time__c > me.Start_Time__c && m.End_Time__c < me.End_Time__c && m.Date__c == me.Date__c) ||(me.Start_Time__c > m.Start_Time__c && me.Start_Time__c < m.End_Time__c && m.Date__c == me.Date__c) || (me.End_Time__c > m.Start_Time__c && me.End_Time__c < m.End_Time__c && m.Date__c == me.Date__c)){
                        v.addError('Meeting is Overlaping with another meeting');
                    }
                }
            }
        }

    }

    //@future (callout=true)
    public static void doRequest(Account a, Meeting__c m){
        System.debug('called Callout');
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.twilio.com/2010-04-01/Accounts/ASID/Messages.json');
        
        
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-urlencoded');
        req.setHeader('Accept', '*/*');
        String username = 'ASID';
        String password = 'SECRET';

        Blob headerValue = Blob.valueOf(username + ':' + password);
        String authorizationHeader = 'BASIC ' +
        EncodingUtil.base64Encode(headerValue);
        req.setHeader('Authorization', authorizationHeader);
        
        System.debug(req.getEndpoint());
        String body = m.Name__c+'/n'+m.Date__c+', - '+m.Start_Time__c+' - '+m.End_Time__c+'/n'+'Vedio Call Link - '+m.Link__c;
        String payload = 'Body='+EncodingUtil.urlEncode(body,'UTF-8')+'&To='+EncodingUtil.urlEncode(a.Phone+'','UTF-8')+'&From='+EncodingUtil.urlEncode('+14582308934','UTF-8');

        System.debug(payload);
        req.setBody(payload);

        // System.debug(reqJSON);
        // String body = JSON.serialize(reqJSON);
        req.setBody(payload);
        System.debug(req.getBody());
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

    }

    public static void schedule(List<Meeting__c> setMeet){
        for(Meeting__c m : setMeet){
            String hour = String.valueOf(m.Start_Time__c.hour()); 
            String min =String.valueOf(m.Start_Time__c.addMinutes(-2).minute()); 
            String ss = String.valueOf(m.Start_Time__c.second()); 
            
            String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
                
            String jobName = 'MyBatchSchedulerJob'; 
            String cronExpression = '0 */5 * * * ?'; 
            System.schedule(jobName, nextFireTime, new tet3Scheduler_class(m));
        }
        
    }

}