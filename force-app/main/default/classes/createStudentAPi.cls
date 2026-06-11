@RestResource(urlMapping='/createStudent')
global class createStudentAPi {
    
    @HttpPost
    global static String myMethod(){
        //Handle Request
        RestRequest req = RestContext.request; //
        String str = req.requestBody.toString(); //(JSON to String) we are converting it into string because after that we want a map of it
        Map<String, Object> mapObj = (Map<String,Object>)json.deserializeUntyped(str);
        System.debug(mapObj.get('Name'));
        
        //Process Request
        Student__c std = new Student__c();
        std.Student_Name__c = String.valueOf(mapObj.get('Name'));
        std.Age__c = Integer.valueOf(mapObj.get('Age'));
        std.Student_Phone__c = String.valueOf(mapObj.get('Phone'));
        std.Student_Email__c = String.valueOf(mapObj.get('Email'));
        insert std;
        
        //Send Response
        return std.id;
    }
    
    @HttpGet
    global static String myMethodGet(){
        return 'Hello This is Get';
    }

}