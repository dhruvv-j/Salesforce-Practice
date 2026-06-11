public class ResponseWrapper {
	public String Name;
    public Integer NumberOfEmployees;
    public Map<String, ContactWrapper> Contacts;
    
    public class ContactWrapper{
    	public String Name;
	}
}