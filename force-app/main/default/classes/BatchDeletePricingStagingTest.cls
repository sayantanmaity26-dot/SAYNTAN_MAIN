/**********************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : 10 Feb 2025
* Class Name      : BatchDeletePricingStagingTest
* Summary         : This test class verifies the functionality of the BatchDeletePricingStaging batch class.
***********************************************************/
@isTest(SeeAllData=FALSE)
public class BatchDeletePricingStagingTest {
@Testsetup
    static void testData(){
        //create test pricing staging records
        List<PricingStaging__c> stagingRecordsList = new List<PricingStaging__c>();
        PricingStaging__c  stagingRecords =new  PricingStaging__c();
        stagingRecords.AccountSAPId__c='12345678'; 
        stagingRecords.Active__c=true;
        stagingRecords.Base_Price__c=null;
        stagingRecords.Discount__c=10;
        stagingRecords.Material_Number__c='12345678';
        stagingRecords.Material_Type__c='FG';
        stagingRecords.Object_Id__c='12345678';
        stagingRecords.Record_Id__c='12345678';
        stagingRecords.Sell_Unit_Of_Measure__c='ICS';
        stagingRecords.Unit_Price__c=10;
        stagingRecordsList.add(stagingRecords);
        insert stagingRecordsList;
    }
    @isTest
    static void  BatchDeletePricingStagingTest(){
        //test method for existing record of weekly Job are deleted from the pricing staging object.
        Test.startTest();
        BatchDeletePricingStaging batch = new BatchDeletePricingStaging();
        Id batchId = Database.executeBatch(batch, 2);
        System.schedule('BatchDeletePricingStaging1', '0 30 9 1/1 * ? *', new BatchDeletePricingStaging());
        Test.stopTest();
        List<PricingStaging__c> Prsta=[SELECT Id FROM PricingStaging__c ];
        //check if records got deleted from Pricing Staging.
        System.assertEquals(0,prsta.size(),'Records got deleted from Pricing Staging');
    }
}