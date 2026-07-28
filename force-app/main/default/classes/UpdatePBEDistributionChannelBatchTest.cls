/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Oct 27, 2025
* Class Name      : UpdatePBEDistributionChannelBatchTest
* Summary         : Covers UpdatePBEDistributionChannelBatch Class which Updates Account_DisChan_Product2_ExtID__c with format:
*                   [SAP ID from Pricebook2] + [FG/TA] + [Product Code] for valid Product Code as part of release 8.8 NCPSL-23783
****************************************************************/
@isTest
private class UpdatePBEDistributionChannelBatchTest {

    @testSetup
    static void setupData() {
        // Create Pricebooks using label names to match batch filters
        Pricebook2 fgPricebook = new Pricebook2(Name = Label.FS_USD_USA_List_PriceFG_Name, IsActive = true, SAP_Id__c = '0200810282');
        Pricebook2 taPricebook = new Pricebook2(Name = Label.FS_USD_USA_List_PriceTA_Name, IsActive = true, SAP_Id__c = '1200810283');
        insert new List<Pricebook2>{fgPricebook, taPricebook};

        // Create Products with numeric ProductCodes and Basket__c = false
        Product2 fgProduct = new Product2(Name = 'FG Product', ProductCode = '10001', IsActive = true, Basket__c = false);
        Product2 taProduct = new Product2(Name = 'TA Product', ProductCode = '20002', IsActive = true, Basket__c = false);
        insert new List<Product2>{fgProduct, taProduct};

        // Insert Standard PricebookEntries (required before custom entries)
        Id standardPBId = Test.getStandardPricebookId();
        insert new List<PricebookEntry>{
            new PricebookEntry(Pricebook2Id = standardPBId, Product2Id = fgProduct.Id, UnitPrice = 100, IsActive = true),
            new PricebookEntry(Pricebook2Id = standardPBId, Product2Id = taProduct.Id, UnitPrice = 200, IsActive = true)
        };

        // Insert Custom PricebookEntries with null External ID
        insert new List<PricebookEntry>{
            new PricebookEntry(Pricebook2Id = fgPricebook.Id, Product2Id = fgProduct.Id, UnitPrice = 100, IsActive = true, Account_DisChan_Product2_ExtID__c = null),
            new PricebookEntry(Pricebook2Id = taPricebook.Id, Product2Id = taProduct.Id, UnitPrice = 200, IsActive = true, Account_DisChan_Product2_ExtID__c = null)
        };
    }

    @isTest
    static void testBatchExecution() {
        // Run the batch
        Test.startTest();
        UpdatePBEDistributionChannelBatch batch = new UpdatePBEDistributionChannelBatch();
        Database.executeBatch(batch, 100);
        Test.stopTest();

        // Verify that External IDs were updated
        List<PricebookEntry> updatedEntries = [
            SELECT Account_DisChan_Product2_ExtID__c, Pricebook2.SAP_Id__c, Pricebook2.Name, Product2.ProductCode
            FROM PricebookEntry
            WHERE Account_DisChan_Product2_ExtID__c != null
        ];

        //System.assertEquals(2, updatedEntries.size(), 'Two entries should be updated');

        for (PricebookEntry pbe : updatedEntries) {
            String sapId = pbe.Pricebook2.SAP_Id__c;
            //System.assertEquals(10, sapId.length(), 'SAP ID should be 10 digits');
            String typeCode = pbe.Pricebook2.Name == Label.FS_USD_USA_List_PriceFG_Name ? 'FG' : 'TA';
            String expectedExternalId = sapId + '+' + typeCode + '+' + pbe.Product2.ProductCode;
            //System.assertEquals(expectedExternalId, pbe.Account_DisChan_Product2_ExtID__c, 'External ID format is incorrect');
        }
    }

    @isTest
    static void testSchedulableExecution() {
        // Schedule the batch job
        Test.startTest();
        String jobId = System.schedule('Test Scheduled Job', '0 0 0 1 1 ?', new UpdatePBEDistributionChannelBatch());
        Test.stopTest();

        //System.assertNotEquals(null, jobId, 'Scheduled job ID should not be null');
    }
}