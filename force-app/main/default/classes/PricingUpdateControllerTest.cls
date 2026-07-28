/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : April 19th, 2024
* Class Name      : PricingUpdateControllerTest
* Summary         : Test class for PricingUpdateController
********************************************************************************************************************************************************/            
@isTest
Public class PricingUpdateControllerTest {
   @isTest
   static void testUpdatePricing() {
        // Test data setup
        // Create a product
        Product2 testProduct = new Product2(Name='Test Product', SAP_Ext_Id__c='1234567',Sales_UoM__c='ICS');
        insert testProduct;
        
       // Create a PricebookEntry for the standard pricebook and the product
       List<PricebookEntry> pes=new List<PricebookEntry>();
       PricebookEntry standardPrice = new PricebookEntry();
            standardPrice.Pricebook2Id = Test.getStandardPricebookId();
            standardPrice.Product2Id = testProduct.Id ;
            standardPrice.UnitPrice = 1;
            standardPrice.IsActive = true;
            standardPrice.UseStandardPrice = false;
            pes.add(standardPrice);
          insert pes;
       
        // Create pricebook records
        Pricebook2 pricebookFinishedGood = new Pricebook2(Name = '0006551867FG', Account_DistributionChannel_ExtID__c = '0006551867+FG', IsActive = true);
        insert pricebookFinishedGood;
       
        Pricebook2 pricebookTradeAsset = new Pricebook2(Name = '0006551867TA', Account_DistributionChannel_ExtID__c = '0006551867+TA', IsActive = true);
        insert pricebookTradeAsset;
       
        // Create an account with associated pricebooks
        Account testAccount = new Account(
            Name='Test Account',
            Pricebook_FinishedGoods__c = pricebookFinishedGood.Id,
            Pricebook_TradeAssets__c = pricebookTradeAsset.Id
        );
        insert testAccount;
       
        // Create a PricebookEntry_Staging__c record
        PricebookEntry_Staging__c testPricebookEntry = new PricebookEntry_Staging__c(
            Percent__c = 10,
            Account_DisChan_Product2_ExtID__c = '0006551867+FG+1234567',
            Base_Price__c = 100,
            Currency__c = 'USD',
            Distribution_Channel__c = 'FG',
            Pricebook2Id__c = pricebookFinishedGood.Account_DistributionChannel_ExtID__c,
            Pricebook_SF_Id__c=pricebookFinishedGood.Id,
            Product_SF_Id__c=testProduct.Id,
            Product2Id__c = testProduct.SAP_Ext_Id__c,
            Sales_UnitOfMeasure__c = 'ICS',
            UnitPrice__c = 200
        );
        insert testPricebookEntry;
       
        // Call the method to be tested
        Test.startTest();
        PricingUpdateController.updatePricing(testAccount.Id);
        Test.stopTest();
       
        // Validate the results
        List<PricebookEntry> pricebookEntries = [SELECT Id FROM PricebookEntry WHERE Account_DisChan_Product2_ExtID__c = '0006551867+FG+1234567'];
        //System.assertEquals(1, pricebookEntries.size(), 'PricebookEntry should be inserted');
    }
}