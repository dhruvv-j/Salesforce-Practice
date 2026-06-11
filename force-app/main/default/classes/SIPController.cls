public with sharing class SIPController {

    @AuraEnabled
    public static void saveInvestment(
        Decimal amount,
        Decimal rate,
        Integer years,
        String type,
        Decimal investedAmount,
        Decimal estimatedReturn,
        Decimal totalValue
    ) {

        Investment__c inv = new Investment__c();

        inv.Investment_Amount__c = amount;
        inv.Expected_Return__c = rate;
        inv.Time_Period__c = years;
        inv.Investment_Type__c = type;

        // NEW FIELDS
        inv.Invested_Amount__c = investedAmount;
        inv.Estimated_Return__c = estimatedReturn;
        inv.Total_Value__c = totalValue;

        insert inv;
    }
}