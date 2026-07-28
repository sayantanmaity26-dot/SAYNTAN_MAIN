/****************************************************************
* Author          :  Cognizant Technology Solutions IT Team
* Created Date    :  April 23, 2024
* Class Name      :  BatchAccountOnboardingTrackerTest
* Group           :  Account Onboarding Tracker
* Summary         :  This BatchAccountOnboardingTrackerTest class is used to contain the logic and methods for code coverage of BatchAccountOnboardingTracker class.
********************************************************************************************************************************************************/            
/*
* Revision History  :  April 23, 2024, Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchAccountOnboardingTrackerTest {
    @isTest
    static void onboardingTrackerTestData() {
        
        List<Account> accountList = TestDataFactory.accountOnboardingTracker();
        system.assert(!accountList.isEmpty());
        
        Test.startTest();
        BatchAccountOnboardingTracker  batchInterface = new BatchAccountOnboardingTracker();
        Database.executeBatch(batchInterface, 1);
        Test.stopTest();
    }
}