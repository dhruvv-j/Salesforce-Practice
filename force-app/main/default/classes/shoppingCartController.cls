public class shoppingCartController {
    
    @AuraEnabled(cacheable = true)
    public static List<PricebookEntry> getProducts(){
        List<PricebookEntry> prodWithPrice;
        try {
            prodWithPrice = [SELECT Id, Product2Id, Product2.Name, Product2.DisplayUrl, Product2.ProductCode, UnitPrice FROM PricebookEntry 
            WHERE Product2.Name LIKE 'Blender%' AND Pricebook2.Name = 'Standard Price Book'];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return prodWithPrice;
    }
}