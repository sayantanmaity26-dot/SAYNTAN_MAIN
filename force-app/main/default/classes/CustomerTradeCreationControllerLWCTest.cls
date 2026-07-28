/** Test class for 'CustomerTradeCreationControllerLWC'
*  @name       CustomerTradeCreationControllerLWCTest
*  @author     Cognizant
*  @version    6.0
*/
@IsTest(seeAllData=false)
private class CustomerTradeCreationControllerLWCTest {
    /** Sets up test data for class
*  @name   setup
*/
    @testSetup
    static void setup() {
        Id RecordTypeAcc = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id RecordTypeNewDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('New_Deal').getRecordTypeId();
        Id RecordTypeExistingDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('Existing_Deal').getRecordTypeId();
        Account a1 = new Account(Name= 'Account data One',Account_Type__c='SAP Account',SAP_Ext_ID__c='9475313296',recordtypeid=RecordTypeAcc);
        insert a1;
        Opportunity Opp = new Opportunity(Name='Opp Account Data One',AccountId=a1.Id, StageName='Target',CloseDate=System.today());
        insert Opp;
        Proforma__c Objproforma = new Proforma__c(Opportunity__c = Opp.Id,New_or_Existing_Customer__c ='Existing');
        insert Objproforma;
        List<Deal__c> dealList =new List<Deal__c>();
        Deal__c ObjNewdeal= new Deal__c(Proforma__c = Objproforma.Id,recordTypeId =RecordTypeNewDeal);
        dealList.add(ObjNewdeal);
        Deal__c ObjExisitngdeal= new Deal__c(Proforma__c = Objproforma.Id,recordTypeId =RecordTypeExistingDeal);
        dealList.add(ObjExisitngdeal);
        insert dealList;
    } 
    /** isTest  for class
*  @name   isTest
*/
    @isTest
    static void createCustomerTradeTest() {
        Id RecordTypeNewDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('New_Deal').getRecordTypeId();
        Id RecordTypeExistingDeal = Schema.SObjectType.Deal__c.getRecordTypeInfosByDeveloperName().get('Existing_Deal').getRecordTypeId();
        Profile profileId = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        List<String> newDealId = new List<String>();
        List<String> exisitngDealId = new List<String>();
        String NewDealList = [SELECT Id from Deal__c where RecordTypeId = :RecordTypeNewDeal LIMIT 1].Id;
        newDealId.add(NewDealList);
        String exisitngDealList = [SELECT Id from Deal__c where RecordTypeId = :RecordTypeExistingDeal LIMIT 1].Id;
        exisitngDealId.add(exisitngDealList);
        System.runAs(thisUser){
            Test.startTest();
            CustomerTradeCreationControllerLWC.createCustomerTrade(newDealId);
            CustomerTradeCreationControllerLWC.createCustomerTrade(exisitngDealId);
            List<Customer_Trade__c> newCt = CustomerTradeCreationControllerLWC.getLists(NewDealList,'New');
            List<Customer_Trade__c> exisitngCt = CustomerTradeCreationControllerLWC.getLists(exisitngDealList,'Existing');
            Test.stopTest();
            System.assertEquals(2,newCt.size());
            System.assertEquals(2,exisitngCt.size());
        }
    }
}