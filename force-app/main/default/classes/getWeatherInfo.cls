public class getWeatherInfo {
	
    public static void weatherInfo(Decimal Lat, Decimal Lon, Id IdOfProperty){
		Double temp; Double humidity;
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://api.openweathermap.org/data/2.5/weather?appid=54581503880f42957d84d960feef56be&lat='+Lat+'&lon='+Lon+'&units=metric');
        req.setMethod('POST');
        System.debug('Endpoint: ' + req.getEndpoint());
        
        
        
        Http htp = new Http();
        HttpResponse res = htp.send(req);
		
        if(res.getStatusCode() == 200) {

            // Deserialize the JSON string into collections of primitive data types.
        	Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        	// Cast the values in the 'animals' key as a list
        	Map<String, Object> weatherInf = (Map<String, Object>)results.get('main');
            temp = (double)weatherInf.get('temp');
            humidity = (double)weatherInf.get('humidity');
        }
        
        Date d = System.today();
        try{
            //, Property_Detail__c=(Id)IdOfProperty
            if(IdOfProperty != null){
                Weather_Information__c w = new Weather_Information__c(Temperature__c = temp, Humidity__c = humidity, Date_Of_Weather__c=d, Property_Detail__c=(Id)IdOfProperty);
            	insert w;
            }
            
        }catch(Exception e){
            System.debug(e);
        }
        
        
        System.debug(temp+' - '+humidity+' - '+d);
    }
}