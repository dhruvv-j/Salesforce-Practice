public class PropertyTriggerHelper {
    public static void oneWeather(List<Weather_Information__c> weathers){
        for(Weather_Information__c w: weathers){
            if(w.Property_Detail__c != null && w.Date_Of_Weather__c != null){
                w.Unique_Key__c = w.Property_Detail__c+'-'+w.Date_Of_Weather__c;
            }
        }
    }
    /*
    public static void onlyOneWeather(List<Weather_Information__c> weathers){
        List<Id> propId = new List<Id>();
        List<Date> dates = new List<Date>();
        for(Weather_Information__c W: weathers){
            propId.add(W.Property_Detail__c);
            System.debug(propId);
            dates.add(W.Date_Of_Weather__c);
            System.debug(dates);
        }
        
        List<AggregateResult> weatherCount = [Select Count(Id), Property_Detail__c pd, Date_Of_Weather__c dt from Weather_Information__c
                                             Where Property_Detail__c in :propId AND Date_Of_Weather__c in :dates GROUP BY  Property_Detail__c,Date_Of_Weather__c];
        System.debug(weatherCount);
        Map<Date, List<Map<Id,Integer>>> propToDateToCount = new Map<Date, List<Map<Id,Integer>>>();
        
        for(AggregateResult agr: weatherCount){
            if(!propToDateToCount.containsKey((Date)agr.get('dt'))){
                propToDateToCount.put((Date)agr.get('dt'), new List<Map<Id,Integer>>());
            }else{
                Map<Id, Integer> propMap = new Map<Id, Integer>();
                propMap.put((Id)agr.get('pd'),(Integer)agr.get('expr0'));
                Date dt = (Date)agr.get('dt');
                propToDateToCount.get(dt).add(propMap);
            }
        }
        
        for(Weather_Information__c W: weathers){
            
        }
     }
    
    public static void updadteFarmerId(Map<Id, Property_Detail__c> oldFarmer, Map<Id, Property_Detail__c> newFarmer){
        for(Id propId: oldFarmer.keySet()){
            if(oldFarmer.get(propId).Customer_Name__c == null && newFarmer.get(propId).Customer_Name__c != null){
                oldFarmer.get(propId).Farmer_ID__c = oldFarmer.get(propId).Customer_Name__c;
            }
        }
    }
    
    public static void preventNewFarmer(Map<Id, Property_Detail__c> oldFarmer, Map<Id, Property_Detail__c> newFarmer){
        
       for(Id propId: oldFarmer.keySet()){
           if(oldFarmer.get(propId).Customer_Name__c != null && newFarmer.get(propId).Customer_Name__c != null && oldFarmer.get(propId).Customer_Name__c != newFarmer.get(propId).Customer_Name__c){
            if(oldFarmer.get(propId).Farmer_ID__c != null && oldFarmer.get(propId).Farmer_ID__c != ''){
                oldFarmer.get(propId).addError('Property already has Farmer');
            }
          }
        }
    }
    */
    public static void claimCreation(List<Claim__c> newClaim){
       	System.debug('Claim Validation Called');
        List<Id> propId = new List<Id>();
        List<Date> dates = new List<Date>();
        for(Claim__c c: newClaim){
            propId.add(c.Property_Detail__c);
            dates.add(c.Claim_Date__c);
        }
        Map<Id, Property_Detail__c> idToProp = new Map<Id, Property_Detail__c>([Select Id, Threshold_Temperature__c, Threshold_Humidity__c from Property_Detail__c
                                           Where Id in :propId]); 
         
        
        List<Weather_Information__c> wIR = [Select Id, Temperature__c, Humidity__c, Date_Of_Weather__c,Property_Detail__c from Weather_Information__c
                                           Where Date_Of_Weather__c in :dates AND Property_Detail__c in :propId];
        Map<Date, Map<Property_Detail__c,Weather_Information__c>> dateWithPropWeather = new Map<Date, Map<Property_Detail__c,Weather_Information__c>>();
        
        for(Weather_Information__c w: wIR){
            Date d = w.Date_Of_Weather__c;
            Property_Detail__c p = idToProp.get(w.Property_Detail__c);
            Map<Property_Detail__c, Weather_Information__c> propWithWeather = new Map<Property_Detail__c,Weather_Information__c>();
            propWithWeather.put(p,w);
            
            if(!dateWithPropWeather.containsKey(d)){
                dateWithPropWeather.put(d, propWithWeather);
            }
            else{
                Map<Property_Detail__c, Weather_Information__c> pWithW = dateWithPropWeather.get(d);
            	pWithW.put(p,w);
                dateWithPropWeather.put(d, pWithW);
            }
        }
        
        for(Claim__c c: newClaim){
            Property_Detail__c p = idToProp.get(c.Property_Detail__c);
           	Weather_Information__c w = dateWithPropWeather.get(c.Claim_Date__c).get(p);
            Decimal temp = w.Temperature__c;
            Decimal hum = w.Humidity__c;
            System.debug(temp+'-'+hum);
            
            Decimal thresTemp = p.Threshold_Temperature__c;
            Decimal threshHumi = p.Threshold_Humidity__c;
            System.debug(thresTemp+'-'+threshHumi);
            
            if(temp <= thresTemp && hum <= threshHumi){
                c.addError('Claim cant be Created');
            }
        }
        
          
    }
    public static void claimEmail(List<Claim__c> claims){
        System.debug('Claim Email Called');
        List<Id> propId = new List<Id>();
        List<Date> dates = new List<Date>();
        for(Claim__c c: claims){
            propId.add(c.Property_Detail__c);
            dates.add(c.Claim_Date__c);
        }
        Map<Id, Property_Detail__c> idToProp = new Map<Id, Property_Detail__c>([Select Id,Name, Threshold_Temperature__c, Threshold_Humidity__c from Property_Detail__c
                                           Where Id in :propId]); 
         
        
        List<Weather_Information__c> wIR = [Select Id, Temperature__c, Humidity__c, Date_Of_Weather__c,Property_Detail__c from Weather_Information__c
                                           Where Date_Of_Weather__c in :dates AND Property_Detail__c in :propId];
        Map<Date, Map<Property_Detail__c,Weather_Information__c>> dateWithPropWeather = new Map<Date, Map<Property_Detail__c,Weather_Information__c>>();
        
        for(Weather_Information__c w: wIR){
            Date d = w.Date_Of_Weather__c;
            Property_Detail__c p = idToProp.get(w.Property_Detail__c);
            Map<Property_Detail__c, Weather_Information__c> propWithWeather = new Map<Property_Detail__c,Weather_Information__c>();
            propWithWeather.put(p,w);
            
            if(!dateWithPropWeather.containsKey(d)){
                dateWithPropWeather.put(d, propWithWeather);
            }
            else{
                Map<Property_Detail__c, Weather_Information__c> pWithW = dateWithPropWeather.get(d);
            	pWithW.put(p,w);
                dateWithPropWeather.put(d, pWithW);
            }
        }
        
        List<Claim__c> claimWithCon = [Select Id, Contact__r.Email , Claim_Date__c, Property_Detail__r.Name from Claim__c
                                      Where Id in :claims];
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(Claim__c c: claimWithCon){
            Property_Detail__c p = idToProp.get(c.Property_Detail__c);
           	Weather_Information__c w = dateWithPropWeather.get(c.Claim_Date__c).get(p);
            Date d = c.Claim_Date__c;
            String emailAdd = ''+ c.Contact__r.Email;
            Decimal temp = w.Temperature__c;
            Decimal hum = w.Humidity__c;
            System.debug(temp+'-'+hum+'-'+emailAdd+'-'+d+'');
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        	email.setToAddresses(new String[]{emailAdd});
        	email.setSubject('Claim has been Approved');
        	email.setPlainTextBody('Claim is Created for \n Property - '+p.Name+' \n Temperature - '+temp+ '\n Humidity - '+ hum +'\n Date - '+ d+'');
            System.debug(email.getPlainTextBody());
        	emails.add(email);
        }
        Messaging.sendEmail(emails);
    }
}