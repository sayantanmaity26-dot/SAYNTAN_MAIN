/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Feb 8, 2024
* Class Name      : BatchPricingSyncStagingHistoryTest
* Group           : Pricing and Data Validation
* Summary         : This BatchPricingSyncStagingHistoryTest class is used to test overall code coverage in BatchPricingSyncStagingHistory class
********************************************************************************************************************************************************/
/*
* Revision History  :  Feb 8, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchPricingSyncStagingHistoryTest {
    @Testsetup
    static void testData(){
        //create test pricebook entry staging records
        List<PricebookEntry_Staging__c> stagingDataList = new List<PricebookEntry_Staging__c>();
        PricebookEntry_Staging__c  stagingData =new  PricebookEntry_Staging__c();
        //stagingData.Name='';
        stagingData.Percent__c=10;
        stagingData.Account_DisChan_Product2_ExtID__c='12345678';
        stagingData.Base_Price__c=null ;
        stagingData.Currency__c='USD';
        stagingData.Failure_Description__c='Description';
        stagingData.IsActive__c=true;
        stagingData.IsDuplicate__c=false;
        stagingData.IsFailure__c=false;
        stagingData.IsValid__c=false;
        stagingData.IsProcessed__c=false;
        stagingData.Pricebook2Id__c='12345678';
        stagingData.Product2Id__c='12345678';
        stagingData.Sales_UnitOfMeasure__c='';
        stagingData.UnitPrice__c=10;
        stagingData.IsSync_History__c=false;
        stagingDataList.add(stagingData);
        insert stagingDataList;
        
        
     }
    @isTest
    static void testBatchExecution() {
       
        Test.startTest();
        BatchPricingSyncStagingHistory batch = new BatchPricingSyncStagingHistory();
        Id batchId = Database.executeBatch(batch, 1);
        Test.stopTest();
        List<PricebookEntry_History__c > pbeHis=[select id from PricebookEntry_History__c];
        //check if records moved to pricebook entry history table.
        //System.assertEquals(1,pbeHis.size(),'Records Moved to staging table');
    }
}