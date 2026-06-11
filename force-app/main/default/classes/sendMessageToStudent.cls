public class sendMessageToStudent {
    @future(callout=true)
    public static void myMethod(String Name, String Phone, String Email){
		HttpRequest req = new HttpRequest();
        req.setEndPoint('https://api.twilio.com/2010-04-01/Accounts/ASID/Messages.json');
        req.setMethod('POST');
        
        //Authentication || Authorization
        //Uses Basic Authentication
        //Username : Account SID
        //Password : Auth Token
        //U:P Concatenante and convert it into Base64 format use Blob
        Blob b = Blob.valueOf('ASID:SECRET');
        String s = EncodingUtil.base64Encode(b);
        
        //Request Parameters
        req.setHeader('Authorization', 'Basic '+s);
        
        String msg = 'Hello '+Name;
        String body = 'From='+EncodingUtil.urlEncode('+13292012427','UTF-8')+'&To='+EncodingUtil.urlEncode(Phone,'UTF-8')+'&Body='+EncodingUtil.urlEncode(msg,'UTF-8');
        
        req.setBody(body);
        
        HttpResponse res = new HttpResponse();
        
        Http htp = new Http();
        //res = htp.send(req);
    }
    
    @future(callout=true)
    public static void getLocation(String IP, ID idOfStudent){
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://ipapi.co/'+IP+'/json/');
        req.setMethod('GET');
        HttpResponse res = new HttpResponse();
        Http htp = new Http();
        res = htp.send(req);
        String jsonString = res.getBody();
        
        //Json Parsing
        String stdCity = '';
        JSONParser parser = JSON.createParser(jsonString);
        while(parser.nextToken() != null){
            if(parser.getCurrentToken() == JSONToken.FIELD_NAME){
                String text = parser.getText();
                parser.nextToken();
                if(text == 'city'){
                    stdCity = parser.getText();
                    break;
                }
            }
        }
        Student__c st = new Student__c(Id = idOfStudent);
        st.IP_Location__c = stdCity;
        update st;
    }
}