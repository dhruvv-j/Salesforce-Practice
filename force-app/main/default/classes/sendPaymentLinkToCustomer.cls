public class sendPaymentLinkToCustomer {

    public static String generatePaymentLink(Opportunity opp){
		System.debug('API start with Opp '+ opp);
        List<OpportunityLineItem> olList = [
            SELECT Id, OpportunityId, TotalPrice, Quantity, 
                   PriceBookEntry.Product2.Name 
            FROM OpportunityLineItem 
            WHERE OpportunityId = :opp.Id
        ];

        Http htp = new Http();
        HttpRequest req = new HttpRequest();

        req.setEndpoint('https://api.stripe.com/v1/checkout/sessions');
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer SECRETKEY');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');

        String success_url = 'https://example.com/success';
        String body = 'mode=subscription';
        body += '&success_url=' + EncodingUtil.urlEncode(success_url, 'UTF-8');

        Integer idx = 0;

        for(OpportunityLineItem oli : olList){

            Decimal unitAmount = (oli.TotalPrice / oli.Quantity) * 100;

            body += '&line_items['+ idx +'][price_data][currency]=usd';
            body += '&line_items['+ idx +'][price_data][product_data][name]=' +
                    EncodingUtil.urlEncode(oli.PriceBookEntry.Product2.Name,'UTF-8');
            body += '&line_items['+ idx +'][price_data][unit_amount]=' +
                    String.valueOf(unitAmount.setScale(0));
            body += '&line_items['+ idx +'][price_data][recurring][interval]=month';
            body += '&line_items['+ idx +'][quantity]=' +
                    String.valueOf(oli.Quantity.intValue());

            idx++;
        }

        req.setBody(body);

        try{
            HttpResponse res = htp.send(req);
			
            System.debug('Status Code: ' + res.getStatusCode());
			System.debug('Response Body: ' + res.getBody());
            if(res.getStatusCode() == 200){
                Map<String, Object> responseMap =
                    (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

                return (String) responseMap.get('url');
            }
        }
        catch(Exception e){
            System.debug('Callout Error: ' + e.getMessage());
        }
		System.debug('API Exit');
        return null;
    }
}