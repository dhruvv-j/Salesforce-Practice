@RestResource(urlMapping='/createCase')
global class createModelCase {
	@HttpPost
    global static String myMethod(){
        RestRequest req = RestContext.request;
        String str = req.requestBody.toString();
        ModelCaseWrapper mcw = (ModelCaseWrapper)JSON.deserialize(str, ModelCaseWrapper.class);
        String stepTakenValues = '';
        for(String s: mcw.TroubleshootingStepsTaken){
            stepTakenValues += (';' +s);
        }
        stepTakenValues = stepTakenValues.substring(1);
        
        Tracker_Model__c tm = [Select Id, Name__c from Tracker_Model__c where Name__c = :mcw.TrackerModel LIMIT 1];
        Model_Case__c prevC = [Select Id, Name from Model_Case__c where Name = :mcw.PreviousCase LIMIT 1];
        Model_Case__c mCase = new Model_Case__c(Description__c=mcw.Description, Sync_Issue__c=mcw.SyncIssue, User_Name__c=mcw.UserName, User_Email__c = mcw.UserEmail, Subject__c = mcw.Subject, Tracker_Model__c = (Id)tm.Id, Previous_Case__c = (Id)prevC.Id, Troubleshooting_Steps_Taken__c = stepTakenValues );
        Database.SaveResult sr = Database.insert(mCase, false);
		Model_Case__c insertedCase = [Select Id, Name from Model_Case__c where Id = :mCase.Id LIMIT 1];        
        if(sr.isSuccess()){
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[]{mcw.UserEmail});
            mail.setSubject('Your Case Registration Confirmation\r\n');
            mail.setPlainTextBody('Dear '+ mcw.UserName+'\r\n We are pleased to inform you that your case has been successfully registered with us. Here are the details: \r\n - Case Number: '+ insertedCase.Name+'\r\n- Previous Case: '+ mcw.PreviousCase+ '\r\n- Subject: '+ mcw.Subject + '\r\n- Description: '+ mcw.Description +'\r\n \r\n Our team is now reviewing your case and will get back to you shortly with further updates.\r\n \r\n Thank you for reaching out to us. \r\n \r\n  Best Regards \r\n Cyntexa');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                
            System.debug('Email sent Successfully');
            return 'true';
        }
    
        return 'false';
    }
}