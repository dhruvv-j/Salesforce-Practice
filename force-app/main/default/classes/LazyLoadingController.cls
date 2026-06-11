public with sharing class LazyLoadingController {

    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts(Integer limitSize, Integer offset){
        return [SELECT Id,Name,Rating FROM Account LIMIT :limitSize OFFSET :offset];
        
    }

    //OrderNumber
    //
    @AuraEnabled(cacheable=true)
    public static List<Order> getOrders(Integer limitSize, Integer offset, Date startdate, Date enddate, String orderId){
        System.debug('getOrder Function called');
        system.debug(startdate +' - '+ enddate +' - '+ orderId);
        String query = 'Select Id, OrderNumber, EffectiveDate,CreatedDate, Account.Name, AccountId, Status, TotalAmount FROM Order WHERE Id != null';
        
        if(startdate != null && enddate != null){
            query += ' AND EffectiveDate >= :startdate AND EndDate <= :enddate';
        }
        System.debug(orderId);
        if(orderId != null && orderId != ''){
            System.debug('true'+orderId);
            query += ' AND OrderNumber = \''+orderId+'\'';
        }

        query += ' LIMIT :limitSize OFFSET :offset';
        List<Order> orderList = Database.query(query);
        System.debug(query);
        System.debug(orderList);
        return orderList;
    }

    @AuraEnabled(cacheable=true)
    public static Order getOrderDetails(String recordId){
        Order singleOrder = [SELECT Id, OrderNumber,CreatedDate, Account.Name, Status, TotalAmount
                                     FROM Order
                                     WHERE Id = :recordId
                                     Limit 1];
    return singleOrder;
    }

    @AuraEnabled(cacheable=true)
    public static List<OrderItem> getOrderItems(String recordId){
        List<OrderItem> orderItemList = [SELECT Id, Product2.Name, OrderId, Quantity, UnitPrice, TotalPrice
                                     FROM OrderItem
                                     WHERE OrderId = :recordId
                                     ];
    return orderItemList;
    }
}