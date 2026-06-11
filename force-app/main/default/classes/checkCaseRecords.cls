public class checkCaseRecords {
    public static void getCaseSummary(){
        List<AggregateResult> sg  = [Select Count(Id), Status from Case GROUP BY Status];
        System.debug(sg);
    }
}