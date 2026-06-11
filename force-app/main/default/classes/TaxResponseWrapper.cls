public class TaxResponseWrapper {
	public Integer SuccessCount;
    public Integer FailedCount;
    public recordClass[] Records;
    
    public class recordClass{
        public String record;
        public String error;
    }
}