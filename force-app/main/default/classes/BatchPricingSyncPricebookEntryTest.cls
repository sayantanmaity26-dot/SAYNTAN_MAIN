/****************************************************************
* Author          :  Cognizant Technology Solutions IT Team
* Created Date    :  March 21, 2024
* Class Name      :  BatchPricingSyncPricebookEntryTest
* Group           :  Pricing and Data Validation
* Summary         :  This BatchPricingSyncPricebookEntryTest class is used to contain the logic and methods for code coverage of BatchPricingSyncPricebookEntry Test class.
********************************************************************************************************************************************************/            
/*
* Revision History  :  March 21, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchPricingSyncPricebookEntryTest {
    @isTest
    static void listingsAndPricingTestData() {
        
        Product2 objProduct = new Product2(); 
        objProduct.Name = ' Test Product';
        objProduct.Description='Test Product Entry For Product';
        objProduct.productCode = '0273892894'+'FG';
        objProduct.SAP_Ext_Id__c = '0273892894';
        objProduct.IsActive = true;
        insert objProduct;
        
        Pricebook2 objPricebook = new Pricebook2(); 
        objPricebook.Name = 'Basket Test Frapuccino';
        objPricebook.Description = 'Test Product 6';
        objPricebook.Account_DistributionChannel_ExtID__c = 'P000001001';
        objPricebook.IsActive = true;
        insert objPricebook;
        
        PricebookEntry_Staging__c objPricebookEntry = new PricebookEntry_Staging__c(); 
        objPricebookEntry.Pricebook2Id__c = 'P000001001';
        objPricebookEntry.Product2Id__c = '0273892894';
        objPricebookEntry.Account_DisChan_Product2_ExtID__c = '56754367';
        objPricebookEntry.Base_Price__c = 20;
        objPricebookEntry.IsActive__c = true;
        objPricebookEntry.IsLatest__c = true;
        objPricebookEntry.IsValid__c = true;
        objPricebookEntry.Percent__c = 10;
        objPricebookEntry.Currency__c = 'USD';
        objPricebookEntry.IsProcessed__c = false;
        objPricebookEntry.IsDuplicate__c = false;
        insert objPricebookEntry;
        system.debug('objPricebookEntry>>>>>'+ objPricebookEntry);
        
        Test.startTest();
        BatchPricingSyncPricebookEntry  batchPricingSync = new BatchPricingSyncPricebookEntry();
        Database.executeBatch(batchPricingSync, 1);
        Test.stopTest();
        
    }
}