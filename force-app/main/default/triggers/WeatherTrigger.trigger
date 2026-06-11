trigger WeatherTrigger on Weather_Information__c (before insert) {
    if(trigger.isBefore){
        if(Trigger.isInsert){
            PropertyTriggerHelper.oneWeather(Trigger.new);
        }
    }
}