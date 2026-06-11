public class ContactAndTaxWrapper {
	public String Name{get;set;}
    public String Email{get;set;}
    public TaxClass[] Salaries{get;set;}
    
    public class TaxClass{
        public Integer Amount{get;set;}
        public String Month{get;set;}
        public String externalId{get;set;}
    }
}