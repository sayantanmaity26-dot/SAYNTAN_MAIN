@isTest
public class CopyPricebookEntriesBatch_Test {
 
      @isTest
    public static void testCopyPricebookEntriesBatch() {
        // Step 1: Create Test Data (Products)
        Product2 product1 = new Product2(Name = 'Test Product 1', ProductCode = 'P1', IsActive = true);
        Product2 product2 = new Product2(Name = 'Test Product 2', ProductCode = 'P2', IsActive = true);
        insert new List<Product2>{product1, product2};
 
        // Create a Standard Pricebook (Standard Pricebook ID is always available in Salesforce)
        Id standardPricebookId = Test.getStandardPricebookId();
        PricebookEntry standardPrice1 = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
Product2Id = product1.Id,
            UnitPrice = 10.0,
            IsActive = true
        );
        PricebookEntry standardPrice2 = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
Product2Id = product2.Id,
            UnitPrice = 20.0,
            IsActive = true
        );
        insert new List<PricebookEntry>{standardPrice1, standardPrice2};
 
        // Step 2: Retrieve Source and Target Pricebook IDs from Custom Metadata
        BatchConfigurations__mdt config = [SELECT Source_Pricebook_FG_Id__c, Source_Pricebook_TA_Id__c, Target_Pricebook_Id__c FROM BatchConfigurations__mdt WHERE MasterLabel = 'CopyPricebookConfig' LIMIT 1];
        Id sourcePricebookFGId = config.Source_Pricebook_FG_Id__c;
        Id sourcePricebookTAId = config.Source_Pricebook_TA_Id__c;
        Id targetPricebookId = config.Target_Pricebook_Id__c;
 
        // Step 3: Create Custom Pricebook Entries for source pricebooks
        PricebookEntry pricebookEntry1 = new PricebookEntry(
            Pricebook2Id = sourcePricebookFGId,
Product2Id = product1.Id,
            UnitPrice = 10.0,
            IsActive = true,
            UseStandardPrice = false
        );
        PricebookEntry pricebookEntry2 = new PricebookEntry(
            Pricebook2Id = sourcePricebookTAId,
Product2Id = product2.Id,
            UnitPrice = 20.0,
            IsActive = true,
            UseStandardPrice = false
        );
        insert new List<PricebookEntry>{pricebookEntry1, pricebookEntry2};
 
        // Step 4: Simulate Target Pricebook Entry (with a potential duplicate)
        PricebookEntry targetPricebookEntry1 = new PricebookEntry(
            Pricebook2Id = targetPricebookId,
Product2Id = product1.Id,
            UnitPrice = 10.0,
            IsActive = true,
            UseStandardPrice = false
        );
        insert targetPricebookEntry1; // Duplicate entry for product1 in target
 
        // Step 5: Call the batch class without constructor (using static or hardcoded values)
        Test.startTest();
        System.debug('--- Executing Batch Process ---');
        CopyPricebookEntriesBatch batch = new CopyPricebookEntriesBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
 
        // Step 6: Verify results
        List<PricebookEntry> targetEntries = [
            SELECT Product2Id, UnitPrice, Pricebook2Id
            FROM PricebookEntry
            WHERE Pricebook2Id = :targetPricebookId
        ];
 
        // Verify that there are only two unique entries in the target pricebook
        System.assertEquals(2, targetEntries.size(), 'The target pricebook should have only 2 unique pricebook entries.');
        System.assertEquals(10.0, targetEntries[0].UnitPrice, 'The unit price for the first product should be 10.0.');
        System.assertEquals(20.0, targetEntries[1].UnitPrice, 'The unit price for the second product should be 20.0.');
        System.debug('--- Test Assertions Passed ---');
    }
   

    @isTest
    static void testScheduledBatchJob() {
        // Test scheduling the batch job to run every hour
        
        Test.startTest();
        CopyPricebookEntriesBatch.scheduleBatchEveryHour();  // This method schedules the batch
        Test.stopTest();
 
        // Assert that the job was scheduled (Check if the job is in the scheduled job queue)
        CronTrigger scheduledJob = [SELECT Id, CronExpression FROM CronTrigger WHERE CronExpression = '0 0 0 * * ?' LIMIT 1];
        System.assertNotEquals(scheduledJob, null, 'The batch job should be scheduled every hour.');
    }
}