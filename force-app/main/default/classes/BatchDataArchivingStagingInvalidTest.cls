/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : June 02, 2024
* Class Name      : BatchDataArchivingStagingInvalidTest
* Group           : Listings and Pricing Validation
* Summary         : This BatchDataArchivingStagingInvalidTest Test class is used to contain the logic and methods for code coverage of BatchDataArchivingStagingInvalid tsssssest class.
********************************************************************************************************************************************************/ 
/*
* Revision History  :  March 21, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchDataArchivingStagingInvalidTest {
 @Testsetup
    static void testData(){
        //create test pricebook entry staging records
        PricebookEntry_Staging__c  stagingData =new  PricebookEntry_Staging__c();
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
        insert stagingData;
        
        Datetime dt = Datetime.now().addDays(-30);
        Test.setCreatedDate(stagingData.Id, dt); 
     }
    
    @isTest
    // Test method for Weekly Job Records older than the last 90 days are deleted from the PricebookEntry History object.  
    static void BatchDataArchivingStagingHistoryTest() {
        Test.startTest();
        BatchDataArchivingStagingInvalid batch = new BatchDataArchivingStagingInvalid();
        Database.executeBatch(batch, 2);
        
        System.schedule('DataArchivingStagingInvalid', '0 30 9 1/1 * ? *', new BatchDataArchivingStagingInvalid()); 
        Test.stopTest();
    }
}