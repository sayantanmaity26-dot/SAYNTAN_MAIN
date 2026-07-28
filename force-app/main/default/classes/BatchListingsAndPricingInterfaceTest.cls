/****************************************************************
* Author          :  Cognizant Technology Solutions IT Team
* Created Date    :  March 21, 2024
* Class Name      :  BatchListingsAndPricingInterfaceTest
* Group           :  Pricing and Data Validation
* Summary         :  This BatchListingsAndPricingInterfaceTest class is used to contain the logic and methods for code coverage of BatchListingsAndPricingInterface class.
********************************************************************************************************************************************************/            
/*
* Revision History  :  March 21, 2024 Cognizant Technology Solutions IT Team (created)

*/
@isTest(SeeAllData=FALSE)
public class BatchListingsAndPricingInterfaceTest {
    
    @isTest
    static void listingsAndPricingTestData() {
        
        List<Product2> productList = TestDataFactory.createProduct(10);
        if(!productList.isEmpty()) {
            insert productList; 
        }
        
        System.assertEquals(productList.size(), 10);
        
        List<Pricebook2> pricebookList = TestDataFactory.createPricebook(10);
        if(!pricebookList.isEmpty()) {
            insert pricebookList; 
        }
        System.assertEquals(pricebookList.size(), 10);
        
        Product2 product = [Select Id, Name FROM Product2 Limit 1];
        Pricebook2 pricebook = [Select Id, Name FROM Pricebook2 Limit 1];
        
        List<PricebookEntry> pricebookEtyList = TestDataFactory.createPricebookEntry(1, pricebook.Id, product.Id);
        if(!pricebookEtyList.isEmpty()) {
            insert pricebookEtyList; 
        }
        System.assertEquals(pricebookList.size(), 10);
        
        List<PricebookEntry_Staging__c> pricebookEntryList = TestDataFactory.createPricebookEntryStaging(10);
        if(!pricebookEntryList.isEmpty()) {
            insert pricebookEntryList; 
        }
        System.assertEquals(pricebookEntryList.size(), 10);
        
        Test.startTest();
        BatchListingsAndPricingInterface  batchInterface = new BatchListingsAndPricingInterface();
        Database.executeBatch(batchInterface, 10);
        
        System.schedule('PricebookEntrySyncBatch1', '0 30 9 1/1 * ? *', new BatchListingsAndPricingInterface());
        Test.stopTest();
        //Lead leads = [select rating from lead where id=:l.Id];
        //system.assertEquals('Warm', leads.Rating);
    }
}