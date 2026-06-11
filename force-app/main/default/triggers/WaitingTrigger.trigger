trigger WaitingTrigger on Waitlists__c (after insert) {
	if(Trigger.isAfter && Trigger.isInsert){
        System.debug('Waiting trigger called');
        CyntexaHelper.sendPdfEmail(null, Trigger.new, 'Waiting');
    }
}