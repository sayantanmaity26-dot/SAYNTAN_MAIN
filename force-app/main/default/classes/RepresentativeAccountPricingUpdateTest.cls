/*
*    @author :  Cognizant Technology solutions  
*    @description : Test Class for RepresentativeAccountPricingUpdate
*	 @lastmodified : Feb 17, 2025
*/
@isTest(SeeAllData=False)
public class RepresentativeAccountPricingUpdateTest {
    @isTest
    static void RepresentativeAccountPricingUpdateTest1() {
    
       Id standardPB=Test.getStandardPricebookId();
      
        List<String> accIds=new List<String>();
       List<PriceBookEntry> pes= new List<PriceBookEntry>();

        Account acc=new Account();
        acc.Account_Type__c='SAP Account';
        acc.Name='FS USD USA List Price';
        acc.DBA_Name__c='Tester';
        acc.Price_Group__c='UJ';
        acc.Segment__c='0611';
        acc.IndustryCode__c='061112';
        acc.Route_To_Market__c='Direct Only';
        acc.Banner__c='B0001';
        acc.FSM__c='FSM9999';
        acc.SAP_Ext_ID__c='12345678';
        acc.Pricing_Status__c='Submitted';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;
         accIds.add(acc.id);
        
        List<PricingStaging__c> stagingRecordsList = new List<PricingStaging__c>();
        PricingStaging__c  stagingRecords =new  PricingStaging__c();
        stagingRecords.AccountSAPId__c='12345678'; 
        stagingRecords.Active__c=true;
        stagingRecords.Base_Price__c=null;
        stagingRecords.Discount__c=10;
        stagingRecords.Material_Number__c='12345678';
        stagingRecords.Material_Type__c='FG';
        stagingRecords.Object_Id__c=acc.id;
        stagingRecords.Record_Id__c='12345678';
        stagingRecords.Sell_Unit_Of_Measure__c='ICS';
        stagingRecords.Unit_Price__c=10;
        stagingRecordsList.add(stagingRecords);
 
        insert stagingRecordsList;
       
        Product2 p1 = new Product2();
        p1.Name='Test877898991';
        p1.Productcode='12345678';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='12345678';
        insert p1;
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = true;
        pbe1.Product2ID = p1.Id;
        pbe1.Pricebook2Id = standardPB;
        pbe1.UnitPrice = 1;        
        pbe1.UseStandardPrice = false;
        pbe1.Account_DisChan_Product2_ExtID__c='12345678';
        insert pbe1;
       
      
       
     
        Test.startTest();
        RepresentativeAccountPricingUpdate  batchPricing = NEW RepresentativeAccountPricingUpdate(accIds);
        Database.executeBatch(batchPricing,1);
        Test.stopTest();  
        }
    
        @isTest
        static void RepresentativeAccountPricingUpdateTest2() {
          
        List<String> accIds=new List<String>(); 
        List<PriceBookEntry> pes= new List<PriceBookEntry>();
        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c='SAP Account';
        acc.Name='FS USD USA List Price';
        acc.DBA_Name__c='Tester';
        acc.Price_Group__c='UJ';
        acc.Segment__c='0611';
        acc.IndustryCode__c='061112';
        acc.Route_To_Market__c='Direct Only';
        acc.Banner__c='B0001';
        acc.FSM__c='FSM9999';
        acc.SAP_Ext_ID__c='12345679';
        acc.Pricing_Status__c='Submitted';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;
        accIds.add(acc.id);

        List<PricingStaging__c> stagingRecordsList = new List<PricingStaging__c>();
        PricingStaging__c  stagingRecords2 =new  PricingStaging__c();
        stagingRecords2.AccountSAPId__c='12345679'; 
        stagingRecords2.Active__c=true;
        stagingRecords2.Base_Price__c=null;
        stagingRecords2.Discount__c=10;
        stagingRecords2.Material_Number__c='12345678';
        stagingRecords2.Material_Type__c='TA';
        stagingRecords2.Object_Id__c=acc.id;
        stagingRecords2.Record_Id__c='1234567';
        stagingRecords2.Sell_Unit_Of_Measure__c='ICS';
        stagingRecords2.Unit_Price__c=10;
        stagingRecordsList.add(stagingRecords2);
        insert stagingRecordsList;
            
        Product2 p1 = new Product2();
        p1.Name='Test877898992';
        p1.Productcode='12345678';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='12345678';
        insert p1;
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = true;
        pbe1.Product2ID = p1.Id;
        pbe1.Pricebook2Id = standardPB;
        pbe1.UnitPrice = 1;        
        pbe1.UseStandardPrice = false;
        pbe1.Account_DisChan_Product2_ExtID__c='12345678';
        insert pbe1;

     
        Test.startTest();
        RepresentativeAccountPricingUpdate  batchPricing = NEW RepresentativeAccountPricingUpdate(accIds);
        Database.executeBatch(batchPricing,1);
        Test.stopTest();
            
        }
}