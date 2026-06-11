public with sharing class MassUpdateController {

    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts() {
        return [
            SELECT Id, Name, Email
            FROM Contact
            LIMIT 50
        ];
    }

    @AuraEnabled
    public static void updateContacts(List<Contact> contacts) {
        if (contacts == null || contacts.isEmpty()) {
            return;
        }

        try {
            update contacts;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}