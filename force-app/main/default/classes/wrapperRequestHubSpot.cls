public class wrapperRequestHubSpot{

	public cls_inputs[] inputs;
	public class cls_inputs {
		public String id; //only for Updating Contact
		public cls_properties properties;
	}
	public class cls_properties {
		public String email;	//example@hubot.com
		public String firstname;	//Dow
		public String lastname;	//Dow
	}
}