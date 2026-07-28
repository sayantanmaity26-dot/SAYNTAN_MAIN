/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Class Name      : BatchDataArchivingStagingHistoryTest
* Group           : Listings and Pricing Validation
* Summary         : This BatchDataArchivingStagingHistory sTest class is used to contain the logic and methods for code coverage of BatchDataArchivingStagingHistory Test class.
********************************************************************************************************************************************************/ 
/*
* Revision History  :  March 21, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchDataArchivingStagingHistoryTest {
  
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
        stagingData.IsDuplicate__c=True;
        stagingData.IsFailure__c=false;
        stagingData.IsValid__c=false;
        stagingData.IsProcessed__c=True;
        stagingData.Pricebook2Id__c='12345678';
        stagingData.Product2Id__c='12345678';
        stagingData.Sales_UnitOfMeasure__c='';
        stagingData.UnitPrice__c=10;
        stagingData.IsSync_History__c=True;
        stagingData.CreatedDate=Date.today().addDays(-100);
        stagingDataList.add(stagingData);
        insert stagingDataList;
       // create test pricebook entry history records
       List<PricebookEntry_History__c> priceBookEntryList = new List<PricebookEntry_History__c>();
        
        for(PricebookEntry_Staging__c eachPricebookEntry: stagingDataList){
            PricebookEntry_History__c priceBookObj = new PricebookEntry_History__c();
            priceBookObj.CreatedDate = eachPricebookEntry.CreatedDate;
            priceBookEntryList.add(priceBookObj);
        }
        insert priceBookEntryList;
     }
    
    @isTest
    // Test method for Weekly Job Records older than the last 90 days are deleted from the PricebookEntry History object.  
    static void BatchDataArchivingStagingHistoryTest() {
        Test.startTest();
        BatchDataArchivingStagingHistory batch = new BatchDataArchivingStagingHistory();
        Id batchId = Database.executeBatch(batch, 2);
        
        System.schedule('DataArchivingStagingHistory', '0 30 9 1/1 * ? *', new BatchDataArchivingStagingHistory()); 
        Test.stopTest();
        List<PricebookEntry_History__c > pbeHis=[select id from PricebookEntry_History__c where CreatedDate < LAST_90_DAYS];
        //check if records got deleted from pricebook entry history table.
        System.assertEquals(0,pbeHis.size(),'Records got deleted from staging table');
    }
    
    @isTest
    static void  BatchDataArchivingStagingTest(){
        //test method for existing record of daily Job all successful & duplicate records are deleted from the staging object.
        Test.startTest();
        BatchDataArchivingStaging batch = new BatchDataArchivingStaging();
        Id batchId = Database.executeBatch(batch, 2);
        Test.stopTest();
        List<PricebookEntry_Staging__c> Pbesta=[SELECT Id, Name FROM PricebookEntry_Staging__c WHERE (IsSync_History__c = TRUE AND IsProcessed__c = TRUE)  OR (IsDuplicate__c = TRUE AND IsSync_History__c = TRUE)];
        //check if records got deleted from pricebook Entry staging.
        System.assertEquals(0,pbesta.size(),'Records got deleted from Pricebook Entry Staging');
    }
}