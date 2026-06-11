public with sharing class UserController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts() {
        return [SELECT Id, Name, Email FROM Contact LIMIT 10];
    }

    @AuraEnabled
    public static void updateContacts(List<Contact> contacts) {
        update contacts;
    }
}