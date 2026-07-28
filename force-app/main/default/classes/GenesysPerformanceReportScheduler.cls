global class GenesysPerformanceReportScheduler implements Schedulable{
   
    global void execute(System.SchedulableContext SC) {
        try{
            DateTime day1 = system.Today();
            DateTime day2 = system.Today()+1;
            String interval = day1.formatGmt(NCPConstants.timeFormat)+'/'+day2.formatGmt(NCPConstants.timeFormat);
            GenesysPerformanceReport.getPerformanceReport(interval);
        } catch(Exception e){
            HandleCustomException.logException(e, NCPConstants.GENESYS,NCPConstants.GENESYS,String.valueOf(system.Today()));
        }
   }

}