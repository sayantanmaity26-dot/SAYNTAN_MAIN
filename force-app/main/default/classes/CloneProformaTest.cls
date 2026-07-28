/** Test class for 'CloneProforma'
*  @name      CloneProformaTest
*  @author     Cognizant
*  @version    6.0
*/
@IsTest(seeAllData=false)
private class CloneProformaTest {
    /** Sets up test data for class
*  @name   setup
*/
    @testSetup
    static void setup() { 
        List<Finance_Constants__c> lstOCSConstants = NCP_testUtilityClasses.createFinanceConstants('OCS');
        List<Finance_Constants__c> lstFSConstants = NCP_testUtilityClasses.createFinanceConstants('FS');
        List<Account> lstAcc =  NCP_testUtilityClasses.createAccounts(); 
        List<Opportunity> lstOpp = NCP_testUtilityClasses.createOpportunities(lstAcc[0].Id,null);
        List<Proforma__c> lstProforma = NCP_testUtilityClasses.createProforma(lstOpp[0].Id,'Office Coffee','Existing');            
        List<Revenue_Calculator__c> lstRevenue = NCP_testUtilityClasses.createProformaRevenueCal(lstOpp[0].Id,lstProforma[0].Id,'Existing');
        List<Deal__c> lstDeal = NCP_testUtilityClasses.createDeal(lstProforma[0].Id,'Existing');
        List<Customer_Trade__c> lstCustomerTrade = NCP_testUtilityClasses.createCustomerTrade(lstProforma[0].Id);
        List<Loaned_Equipment_Investment__c> lstLoanedEquip = new List<Loaned_Equipment_Investment__c>();
        Id RecordTypeNewloanEq = Schema.SObjectType.Loaned_Equipment_Investment__c.getRecordTypeInfosByDeveloperName().get('New_Deal_Loaned_Equipment_Investment').getRecordTypeId();
        Id RecordTypeExistingloanEq = Schema.SObjectType.Loaned_Equipment_Investment__c.getRecordTypeInfosByDeveloperName().get('Existing_Deal_Loaned_Equipment_Investment').getRecordTypeId();
        Loaned_Equipment_Investment__c obj ; 
        String newDeal;
        String exDeal;
        for(Deal__c itr:lstDeal){
            obj = new Loaned_Equipment_Investment__c();
            if(itr.RecordType.Name=='New Deal'){
                obj.RecordTypeId= RecordTypeNewloanEq;
                newDeal=itr.Id;
            }else{
                obj.RecordTypeId= RecordTypeExistingloanEq;
                exDeal=itr.Id;
            }
            obj.Deal__c = itr.Id;
            lstLoanedEquip.add(obj);
        }
        insert(lstLoanedEquip);
          
    } 
    /** isTest  for class
*  @name   isTest
*/
    @isTest
    static void createProforma() {
        Id RecordTypeNewDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('New_Deal').getRecordTypeId();
        Id RecordTypeExistingDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('Existing_Deal').getRecordTypeId();
        Profile profileId = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        List<Proforma__c> proformaLst = [Select Id from Proforma__c LIMIT 1];
        List<String> proformaIdlist = new List<string>();
        proformaIdlist.add(proformaLst[0].Id);
        List<Deal__c> dealList =[Select Id From Deal__c where Proforma__c =:proformaIdlist];
        List<String> dealString = new List<String>();
        dealString.add(dealList[0].Id);
        List<String> newdealString = new List<String>();
        newdealString.add(dealList[1].Id);
        System.runAs(thisUser){
            Test.startTest();
            RevenueGrowthLWCController.createRecords(dealString);
            RevenueGrowthLWCController.createRecords(newdealString); 
            CloneProforma.createProforma(proformaIdlist);
            Test.stopTest();
            List<Proforma__c> finalList = [SELECT Id from Proforma__c];
            System.assertEquals(2,finalList.size());
        }
    }
}