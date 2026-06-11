trigger VendorMeetingTrigger on Vendor_Meeting__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert){
        System.debug('Before Insert Triggered');
        tet3MeetingVendor.preventMeeting(Trigger.new);
    }
}