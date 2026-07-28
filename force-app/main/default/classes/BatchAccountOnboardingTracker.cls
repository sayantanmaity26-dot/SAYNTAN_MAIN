/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : April 10, 2024
* Group           : Account Onboarding Tracker
* Class Name      : BatchAccountOnboardingTracker
* Summary         : This Batchable class is used to contain the logic and methods for activating the platform event pending Account Onboarding Tracker records through Mulsoft.
********************************************************************************************************************************************************/            
/*
* Revision History : April 10, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class BatchAccountOnboardingTracker implements Schedulable, Database.Batchable<sObject> {
    
     public void execute(SchedulableContext BC) {
        BatchAccountOnboardingTracker batchJob = new BatchAccountOnboardingTracker();
        Integer BatchSize = Integer.ValueOf(System.Label.AccountOnBoardingBatchSize.deleteWhitespace());
        Database.executeBatch(batchJob, BatchSize);
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = System.Label.OnboardingTrackerQuery;
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> scope) {
        
        List<Account> accountList = new List<Account>();
        DateTime start = system.Now();
        for(Account eachAccounts: scope) {
            while(system.Now() < start.addSeconds(30)){}
            System.debug('strQuery');
            Account_Onboarding_Tracker__e event = new Account_Onboarding_Tracker__e();
            event.Account_Id__c = eachAccounts.Id;
            event.SF_12_Ext_Id__c = eachAccounts.SF_12_Ext_Id__c;
            EventBus.publish(event);
        }
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}