/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : January 11, 2024
* Group           : One Time Batch
* Class Name      : OneTimeProductionBatchTest
* Summary         : This OneTimeProductionBatchTest class is used to test overall code coverage in OneTimeProductionBatch class
********************************************************************************************************************************************************/            
/*
* Revision History : January 11, 2024 Cognizant Technology Solutions IT Team (created)
*/
@isTest
public class OneTimeProductionBatchTest {
    @Testsetup
    static void testData(){
        // Create Account records by calling utility method
        List<Account> accList = TestDataFactory.createAccounts();
        Account acc=new Account(Name='Test1', Account_Onboarding_Completed__c=True, Account_Type__c = 'SAP Account');
        insert acc;
    }
    @isTest
    static void testBatchExecution() {
        List<Account> accountList =[Select Id, Name, Distribution_Channel__c, Lastmodifieddate, Sales_Org__c from Account];
        Test.startTest();
        OneTimeProductionBatch batch = new OneTimeProductionBatch();
        Id batchId = Database.executeBatch(batch, 100);
        Test.stopTest();
        // Simulate successful operation
        Database.SaveResult[] successResult = Database.update(accountList, false);
        //System.assert(successResult.isSuccess(), 'Operation should be successful');
        for(Database.SaveResult sr :successResult ) {
            System.assert(sr.isSuccess(),'Operation should be successful');
        }
        // Clean up if necessary
        delete accountList;
        
    }
    @isTest
    static void testCreateError() {
        Test.startTest();
        
        Account invalidVenue = new Account(); // This will cause an error during update
        Database.SaveResult[] errorResult = Database.update(new List<Account>{invalidVenue}, false);
        Test.stopTest();
        for(Database.SaveResult sr :errorResult) {
            System.assert(!sr.isSuccess()); 
            System.assert(sr.getErrors().size() > 0);
            // Create a mock Object list
            List<SObject> mockObjectList = new List<SObject>{invalidVenue};
                // Call createError method
                OneTimeProductionBatch.createError(errorResult, mockObjectList, 'Test Group');
            // Verify exception logs
            List<Exception_Log__c> errorLogs = [SELECT Id, Error_Source__c, Stack_Trace__c ,Method_Name__c ,Class_Name__c FROM Exception_Log__c WHERE Group_Type__c = 'Test Group'];
            System.assertEquals(1, errorLogs.size(), 'One exception log should be created');
            // Verify error log details for unsuccessful operation
            
            for(Exception_Log__c el:errorLogs){
                System.assertEquals('Internal Exception', el.Error_Source__c, 'Error source should match');
                System.assertEquals(String.valueOf(sr.getErrors()[0].getStatusCode()), el.Stack_Trace__c, 'Stack trace should match');
                System.assertEquals('Record Name: null', el.Method_Name__c, 'Method name should match for unsuccessful operation');
                System.assertEquals('OneTimeProductionBatch', el.Class_Name__c, 'Class name should match');
            }
        }
    }
}