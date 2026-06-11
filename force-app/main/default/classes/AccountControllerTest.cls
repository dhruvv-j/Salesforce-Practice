public with sharing class AccountControllerTest {

    // Method to save an Account record

    @AuraEnabled

    public static Account saveAccount(String name, String description, String industry, String phone) {

        try {

            Account newAccount = new Account(

                Name = name,

                Description = description,

                Industry = industry,

                Phone = phone

            );

            insert newAccount;

            return newAccount; // Return the inserted account

        } catch (Exception e) {

            throw new AuraHandledException('Error saving account: ' + e.getMessage());

        }

    }

}