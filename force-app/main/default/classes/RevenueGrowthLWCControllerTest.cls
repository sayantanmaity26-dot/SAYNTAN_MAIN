@isTest(seeAllData=false)
public class RevenueGrowthLWCControllerTest {
    
    //Below section is added to improve SonarQube issues
    public static final string TIMEZONESIDKEY='America/Los_Angeles'; 
    
    @testSetup static void setup() 
    {	  
        try{
            List<Finance_Constants__c> lstOCSConstants = NCP_testUtilityClasses.createFinanceConstants('OCS');
            List<Finance_Constants__c> lstFSConstants = NCP_testUtilityClasses.createFinanceConstants('FS');
            List<Account> lstAcc =  NCP_testUtilityClasses.createAccounts(); 
            List<Opportunity> lstOpp = NCP_testUtilityClasses.createOpportunities(lstAcc[0].Id,null);
            List<Proforma__c> lstProforma = NCP_testUtilityClasses.createProforma(lstOpp[0].Id,'Office Coffee','Existing');            
            List<Revenue_Calculator__c> lstRevenue = NCP_testUtilityClasses.createProformaRevenueCal(lstOpp[0].Id,lstProforma[0].Id,'Existing');
            List<Deal__c> lstDeal = NCP_testUtilityClasses.createDeal(lstProforma[0].Id,'Existing');
            List<Customer_Trade__c> lstCustomerTrade = NCP_testUtilityClasses.createCustomerTrade(lstProforma[0].Id);
        } catch(Exception e){
            System.debug('Exception'+e);
        }
    }
    
    @isTest
    static void createRevenueGrowthRecordNewDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        String newDeal = [SELECT Id FROM Deal__c WHERE RecordType.Name = 'New Deal' Limit 1].Id; 
        List<String> dealId = new List<String>();
        List<Revenue_Growth__c> revenueGrowthCoffeeList;
        List<Revenue_Growth__c> revenueGrowthNonCoffeeList;
        dealId.add(newDeal);
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            revenueGrowthCoffeeList = RevenueGrowthLWCController.getRecords('Coffee',newDeal);            
            revenueGrowthNonCoffeeList = RevenueGrowthLWCController.getRecords('Non Coffee',newDeal);
        } 
        Test.stopTest();        
        List<Revenue_Growth__c> revenueGrowthList = [Select id from Revenue_Growth__c where deal__c =:newDeal];
        System.assertEquals(10,revenueGrowthList.size());
        System.assertEquals(2,revenueGrowthCoffeeList.size());
        System.assertEquals(8,revenueGrowthNonCoffeeList.size());
    }
    
    @isTest
    static void createRevenueGrowthRecordExistingDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        String existingDeal = [SELECT Id FROM Deal__c WHERE RecordType.Name = 'Existing Deal' Limit 1].Id; 
        List<String> dealId = new List<String>();
        List<Revenue_Growth__c> revenueGrowthCoffeeList;
        List<Revenue_Growth__c> revenueGrowthNonCoffeeList;
        dealId.add(existingDeal);
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            revenueGrowthCoffeeList = RevenueGrowthLWCController.getRecords('Coffee',existingDeal);            
            revenueGrowthNonCoffeeList = RevenueGrowthLWCController.getRecords('Non Coffee',existingDeal);
        } 
        Test.stopTest();        
        List<Revenue_Growth__c> revenueGrowthList = [Select id from Revenue_Growth__c where deal__c =:existingDeal];
        System.assertEquals(10,revenueGrowthList.size());
        System.assertEquals(2,revenueGrowthCoffeeList.size());
        System.assertEquals(8,revenueGrowthNonCoffeeList.size());
    }
    
    @isTest
    static void calculateRevNewDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        String newDeal = [SELECT Id FROM Deal__c WHERE RecordType.Name = 'New Deal' Limit 1].Id; 
        List<String> dealId = new List<String>();
        dealId.add(newDeal);
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);            
        	List<Revenue_Growth__c> revenueGrowthList = [Select id,Core__c,Specialty__c,Limited__c from Revenue_Growth__c where deal__c =:newDeal];
            for(Revenue_Growth__c rg:revenueGrowthList){
                rg.core__c = 90;
                rg.Specialty__c = 10;
                rg.Limited__c = 0;
            }
            update revenueGrowthList;
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
        } 
        Test.stopTest();
        Deal__c dealRec = [select proforma__c from Deal__c where Id =:newDeal Limit 1];
        Revenue_Calculator__c rec = [Select id,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c from Revenue_Calculator__c 
                                     where proforma_Name__c = :dealRec.proforma__c];
        System.assertEquals(0,rec.Yr_Revenue_SBC__c);
        System.assertEquals(0,rec.Yr_Revenue_SBUX__c);

    }
    
    @isTest
    static void calculateRevExistingDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        String existingDeal = [SELECT Id FROM Deal__c WHERE RecordType.Name = 'Existing Deal' Limit 1].Id; 
        List<String> dealId = new List<String>();
        dealId.add(existingDeal);
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            List<Revenue_Growth__c> revenueGrowthList = [Select id,Core__c,Specialty__c,Limited__c from Revenue_Growth__c where deal__c =:existingDeal];
            for(Revenue_Growth__c rg:revenueGrowthList){
                rg.core__c = 90;
                rg.Specialty__c = 10;
                rg.Limited__c = 0;
            }
            update revenueGrowthList;
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
        } 
        Test.stopTest();        
        Deal__c dealRec = [select proforma__c from Deal__c where Id =:existingDeal Limit 1];
        Revenue_Calculator__c rec = [Select id,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c from Revenue_Calculator__c 
                                     where proforma_Name__c = :dealRec.proforma__c];
        System.assertNotEquals(0,rec.Yr_Revenue_SBC__c);
        System.assertNotEquals(0,rec.Yr_Revenue_SBUX__c);
    }
    
    @isTest
    static void calculateRevFSExistingDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        Deal__c existingDeal = [SELECT Id,Proforma__c FROM Deal__c WHERE RecordType.Name = 'Existing Deal' Limit 1];        
        Proforma__c proformaRec = [SELECT Id,Deal_Type__c FROM Proforma__c WHERE Id = :existingDeal.Proforma__c Limit 1];
        proformaRec.Deal_Type__c = 'Foodservice';
        update proformaRec;
        List<String> dealId = new List<String>();
        dealId.add(existingDeal.Id);
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            List<Revenue_Growth__c> revenueGrowthList = [Select id,Product_Category__c,Core__c,Specialty__c,Limited__c from Revenue_Growth__c where deal__c =:existingDeal.Id];
            for(Revenue_Growth__c rg:revenueGrowthList){                
                rg.core__c = 90;
                rg.Specialty__c = 10;
                if(rg.Product_Category__c == 'SBUX'){
                	rg.Limited__c = 0;
                } else {
                    rg.Limited__c = 0;
                }
            }
            update revenueGrowthList;
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
        } 
        Test.stopTest();        
        Deal__c dealRec = [select proforma__c from Deal__c where Id =:existingDeal.Id Limit 1];
        Revenue_Calculator__c rec = [Select id,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c from Revenue_Calculator__c 
                                     where proforma_Name__c = :dealRec.proforma__c];
        System.assertNotEquals(0,rec.Yr_Revenue_SBC__c);
        System.assertNotEquals(0,rec.Yr_Revenue_SBUX__c);
    }
    
    @isTest
    static void calculateRCUpdateOnFSExistingDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        Deal__c existingDeal = [SELECT Id,Proforma__c FROM Deal__c WHERE RecordType.Name = 'Existing Deal' Limit 1];        
        Proforma__c proformaRec = [SELECT Id,Deal_Type__c FROM Proforma__c WHERE Id = :existingDeal.Proforma__c Limit 1];
        proformaRec.Deal_Type__c = 'Foodservice';
        update proformaRec;
        List<String> dealId = new List<String>();
        dealId.add(existingDeal.Id);
        Test.startTest();
        Revenue_Calculator__c updateRev = [Select id,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c from Revenue_Calculator__c 
                                     where proforma_Name__c = :proformaRec.Id];
        
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            update updateRev;
            List<Revenue_Growth__c> updateRg = new List<Revenue_Growth__c>();
            for(Revenue_Growth__c rec : [Select id,Core__c,Specialty__c 
                                         from Revenue_Growth__c where Deal__c = :existingDeal.Id]){
                                             rec.Core__c = 90;
                                             rec.Specialty__c = 10;
                                             updateRg.add(rec);
                                         }
            if(updateRg.size() > 0){
                update updateRg;
            }
            RevenueGrowthLWCController.createRecords(dealId);
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
        } 
        Test.stopTest();       
        
        System.assertEquals(true,RevenueGrowthLWCController.isUpdate);
    }
    
    @isTest
    static void calculateRCUpdateOnFSNewDealTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        Deal__c newDeal = [SELECT Id,Proforma__c FROM Deal__c WHERE RecordType.Name = 'New Deal' Limit 1];        
        Proforma__c proformaRec = [SELECT Id,Deal_Type__c FROM Proforma__c WHERE Id = :newDeal.Proforma__c Limit 1];
        proformaRec.Deal_Type__c = 'Foodservice';
        update proformaRec;
        List<String> dealId = new List<String>();
        dealId.add(newDeal.Id);
        Test.startTest();
        Revenue_Calculator__c updateRev = [Select id,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c from Revenue_Calculator__c 
                                     where proforma_Name__c = :proformaRec.Id];
        
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);
            updateRev.SBC_Units_lbs_per_week__c = 40;
            update updateRev;
            List<Revenue_Growth__c> updateRg = new List<Revenue_Growth__c>();
            for(Revenue_Growth__c rec : [Select id,Core__c,Specialty__c 
                                         from Revenue_Growth__c where Deal__c = :newDeal.Id]){
                                             rec.Core__c = 90;
                                             rec.Specialty__c = 10;
                                             updateRg.add(rec);
                                         }
            if(updateRg.size() > 0){
                update updateRg;
            }
            RevenueGrowthLWCController.createRecords(dealId);
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
        } 
        Test.stopTest();       
        
        System.assertEquals(true,RevenueGrowthLWCController.isUpdate);
    }
    
    @isTest
    static void priceInfoAuraControllerTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        Deal__c  newDeal = [SELECT Id,Proforma__c FROM Deal__c WHERE RecordType.Name = 'New Deal' Limit 1]; 
        List<String> dealId = new List<String>();
        dealId.add(newDeal.Id);
        List<PriceInfoAuraController.wrapperPricingMatrix> priceList = new List<PriceInfoAuraController.wrapperPricingMatrix>();
        Test.startTest();
        System.runAs(thisUser)
        {
            RevenueGrowthLWCController.createRecords(dealId);            
        	List<Revenue_Growth__c> revenueGrowthList = [Select id,Core__c,Specialty__c,Limited__c from Revenue_Growth__c where deal__c =:newDeal.id];
            for(Revenue_Growth__c rg:revenueGrowthList){
                rg.core__c = 90;
                rg.Specialty__c = 10;
                rg.Limited__c = 0;
            }
            update revenueGrowthList;
            RevenueGrowthLWCHelper.calculateDiscountPercentage(dealId);
            priceList = PriceInfoAuraController.getRecord(newDeal.Proforma__c);
        } 
        Test.stopTest();
        System.assertEquals(4,priceList.size());

    }
}