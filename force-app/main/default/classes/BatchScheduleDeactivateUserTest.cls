@isTest
public class BatchScheduleDeactivateUserTest {
    public static testMethod void testschedule() {
        
        Test.StartTest();
        BatchScheduleDeactivateUser testsche = new BatchScheduleDeactivateUser();
        //At 9:00:00am, on every Saturday, every month CRON Expression
        String sch = '0 0 9 ? * SAT';
        String jobid =system.schedule('Test BatchClassForDeactivateUser', sch, testsche );
        testsche.execute(null);
        CronTrigger ct = [Select id , CronExpression from CronTrigger where id = :jobId];
        System.assertEquals(sch,ct.CronExpression);         
        Test.stopTest();
    }
}
