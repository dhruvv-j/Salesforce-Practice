@RestResource(urlMapping='/callWeather')
global class restDAP {
    
    @HttpPost
    global static wrapperRest myMethod(){
        //Handle Request
        RestRequest req = RestContext.request; //
        String str = req.requestBody.toString();//(JSON to String) we are converting it into string because after that we want a map of it
        wrapperReq wr = (wrapperReq)json.deserialize(str, wrapperReq.class);
        System.debug(wr.lat+' - '+wr.lon);
        
        //Process Request
        //Callout
            //weatherApiKey__c - Custom setting to store appid and units
            //NamedCredential for storing callout and authentication
        HttpRequest httpreq = new HttpRequest();
        weatherApiKey__c wInfo = weatherApiKey__c.getValues('apiInfo');
        httpreq.setEndpoint('callout:WeatherAPINamedCredential'+
            '?lat='+wr.lat+
            '&lon='+wr.lon+
            '&appid='+wInfo.apiKey__c+
            '&units='+wInfo.units__c
        );

        httpreq.setMethod('POST');
        System.debug(httpreq);

        Http http = new Http();
        HttpResponse res = http.send(httpreq);
        wrapperRest response = new wrapperRest();
        //Handling callout response
        if(res.getStatusCode() == 200){
            
            Map<String,Object> initialMap = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
            //response = (wrapperRest)initialMap.get('main');
            Map<String,Object> mainMap = (Map<String,Object>)initialMap.get('main');
            response.temp = (Decimal)mainMap.get('temp');
            response.humidity = (Decimal)mainMap.get('humidity');

            
        }
        
                
        //Send Response
        //String jsonString = JSON.serialize(response);
        return response;
    }
}