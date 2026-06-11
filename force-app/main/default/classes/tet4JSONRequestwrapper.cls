public class tet4JSONRequestwrapper{
	public cls_Account Account;
	public class cls_Account {
		public String name;	//New Account
		public String company_external_system_id;	//12345
		public DateTime External_last_modified_datetime;	//2023-09-20T12:00:00Z
		public cls_Opportunities[] Opportunities;
	}
	public class cls_Opportunities {
		public String Name;	//New Opportunity
		public Integer Amount;	//10000
		public String Stage;	//Prospecting
		public String LeadSource;	//Web
		public String external_system_id;	//12345
		public DateTime external_last_modified_datetime;	//2023-09-20T12:00:00Z
	}
}