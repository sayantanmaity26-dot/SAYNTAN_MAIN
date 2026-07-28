/****************************************************************
* Author          :  Cognizant Technology Solutions IT Team
* Created Date    :  March 21, 2024
* Class Name      :  BatchDataArchivingStagingTest
* Group           :  Pricing and Data Validation
* Summary         :  This BatchDataArchivingStagingTest class is used to contain the logic and methods for code coverage of BatchDataArchivingStaging Test class.
********************************************************************************************************************************************************/            
/*
* Revision History  :  March 21, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchDataArchivingStagingTest {
    
    @isTest
    static void  BatchDataArchivingStagingTest() {
        List<PricebookEntry_Staging__c> pricebookEntryList = TestDataFactory.createPricebookEntryStaging(10);
        
        for(PricebookEntry_Staging__c eachPricebookEntry: pricebookEntryList) {
            eachPricebookEntry.IsSync_History__c = true;
            eachPricebookEntry.IsProcessed__c = true;
        }
        if(!pricebookEntryList.isEmpty()) {
            insert pricebookEntryList; 
        }
        System.assertEquals(pricebookEntryList.size(), 10);
        
        Test.startTest();
        BatchDataArchivingStaging  batchStaging = new BatchDataArchivingStaging();
        Database.executeBatch(batchStaging, 10);
        
        Test.stopTest();
    }
    
     @isTest
    static void  BatchHardDeleteStagingRecordsTest() {
        List<PricebookEntry_Staging__c> pricebookEntryList = TestDataFactory.createPricebookEntryStaging(10);
        
        for(PricebookEntry_Staging__c eachPricebookEntry: pricebookEntryList) {
            eachPricebookEntry.IsSync_History__c = true;
            eachPricebookEntry.IsProcessed__c = true;
        }
        if(!pricebookEntryList.isEmpty()) {
            insert pricebookEntryList; 
        }
        System.assertEquals(pricebookEntryList.size(), 10);
        
        Test.startTest();
        BatchHardDeleteStagingRecords  batch = new BatchHardDeleteStagingRecords();
        Database.executeBatch(batch, 10);
        Test.stopTest();
    }
}