@isTest(seeAllData=false)
public class CalculateProformaDetailPNLControllerTest {

    //Below section is added to improve SonarQube issues
    public static final string TIMEZONESIDKEY='America/Los_Angeles';
    
    @testSetup static void setup() {	  
        try{
            List<Finance_Constants__c> lstOCSConstants = NCP_testUtilityClasses.createFinanceConstants('OCS');
            List<Finance_Constants__c> lstFSConstants = NCP_testUtilityClasses.createFinanceConstants('FS');
            List<Account> lstAcc =  NCP_testUtilityClasses.createAccounts(); 
            List<Opportunity> lstOpp = NCP_testUtilityClasses.createOpportunities(lstAcc[0].Id,null);
            List<Proforma__c> lstProforma = NCP_testUtilityClasses.createProforma(lstOpp[0].Id,'Office Coffee','New');            
            List<Revenue_Calculator__c> lstRevenue = NCP_testUtilityClasses.createProformaRevenueCal(lstOpp[0].Id,lstProforma[0].Id,'New');
            List<Deal__c> lstDeal = NCP_testUtilityClasses.createDeal(lstProforma[0].Id,'New');
            List<Customer_Trade__c> lstCustomerTrade = NCP_testUtilityClasses.createCustomerTrade(lstProforma[0].Id);
            List<Revenue_Growth__c> newRevenueGrowthCoffeeList = NCP_testUtilityClasses.createRevenueGrowth(lstDeal[0].id,'New Deal Revenue Growth');            
            List<Loaned_Equipment_Investment__c> newLoanEquipment = NCP_testUtilityClasses.createnewLoanEquipment(lstDeal[0].id,'New Deal Loaned Equipment Investment');
        } catch(Exception e){
            System.debug('Exception'+e);
        }
    }
    
    @isTest
    static void createNewDealCalculateTest(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        Proforma__c proformaRec = [SELECT Id,Deal_Term__c FROM Proforma__c Limit 1];
        proformaRec.Deal_Term__c = '5';
        update proformaRec;
        List<String> proformaId = new List<String>();
        ProformaId.add(proformaRec.Id);
        Test.startTest();
        System.runAs(thisUser)
        {
            CalculateProformaDetailPNLController.calculateRecords(proformaId);
        } 
        Test.stopTest();        
        List<Detail_P_L_Projection__c> recordList = [Select id from Detail_P_L_Projection__c where Proforma__c =:proformaRec.id];
        System.assert( recordList.size() > 80);
    }
    
    @isTest
    static void dealEvalationMatrixGet(){
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() Limit 1];
        String Proforma = [SELECT Id FROM Proforma__c Limit 1].Id;
        List<String> ProformaId = new List<String>();
        ProformaId.add(Proforma);
        List<DealEvalutionMatrixAuraController.wrapperFinacialMetrics> recList = new List<DealEvalutionMatrixAuraController.wrapperFinacialMetrics>();
        Test.startTest();
        System.runAs(thisUser)
        {
            CalculateProformaDetailPNLController.calculateRecords(ProformaId);
            recList = DealEvalutionMatrixAuraController.fetchFinancialMetrics(Proforma);
        } 
        Test.stopTest();
        System.assert( recList.size() == 5);
    }
    
}