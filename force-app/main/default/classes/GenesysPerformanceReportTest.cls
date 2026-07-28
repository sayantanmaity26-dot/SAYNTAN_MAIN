@isTest(seeAllData=false)
private class GenesysPerformanceReportTest {

    @testSetup
    static void setup() {
        Id prId = [Select id from profile where name = 'NCP Sales' limit 1].Id;
        User user1 = TestDataFactory.createTestUser(null,prId,'yogita','pitla');
        user1.Genesys_Id__c = 'd7d15e09-8c23-4e28-9979-6ada7ff05a27';
        insert user1;
    }
    
    @isTest(seeAllData=false)
    static void testPerformanceReport() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new GenesysPerformanceReportMockFactory());
	        
        DateTime day1 = system.Today()-1;
        DateTime day2 = system.Today();
		String interval = day1.formatGmt(NCPConstants.timeFormat)+'/'+day2.formatGmt(NCPConstants.timeFormat);
        Test.startTest();
        GenesysPerformanceReport.getPerformanceReport(interval);
        Test.stopTest();
        Assert.areEqual(0,[Select Id from Exception_Log__c].size());
        Assert.areEqual(3,[Select Id from Genesys_Performance_Logs__c Limit 3].size());
    }
    
    @isTest(seeAllData=false)
    static void testQueueApi() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new GenesysPerformanceReportMockFactory());
        Test.startTest();
        HttpResponse res = GenesysPerformanceReport.getQueueDetails();
        Test.stopTest();
        Assert.areNotEqual(null,res);
    }
    
    @isTest(seeAllData=false)
    static void testSchedulerClass() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new GenesysPerformanceReportMockFactory());
	    
        Test.startTest();
        GenesysPerformanceReportScheduler schJob = new GenesysPerformanceReportScheduler(); 
        String sch ='0 48 * * * ?'; 
        System.schedule('Schedule to update Account Name', sch,schJob);
        Test.stopTest();
        Assert.areEqual(0,[Select Id from Exception_Log__c].size());
    }
}