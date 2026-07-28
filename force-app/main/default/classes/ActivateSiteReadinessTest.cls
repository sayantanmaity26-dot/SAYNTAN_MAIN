/**
* Class Name: ActivateSiteReadinessTest
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Test class for the ActivateSiteReadiness,SyncWithPortalQuote.
*/
@isTest(seeAllData=false)
private class ActivateSiteReadinessTest {
    @testSetup
    static void setup() {
        //Creating Account
        List<Account> accList =  TestDataFactory.createAccounts();
        //Creating Opportunity
        List<Opportunity> oppList = TestDataFactory.createOpportunities(accList[0].Id, accList[0].Pricebook_FinishedGoods__c);
       //Creating quote
       List<Quote> quoList = TestDataFactory.createQuotes(oppList[0].Id,accList[1].Id);
    }
    @isTest
    static void activateControllerTest(){
        List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        String recName = 'Please Ignore';
        String toAddress = 'arjun.acharya@nestle.com, test.invalid@nestle.com';
        String ccAddress = 'test.invalid@nestle.com.invalid';
        quote quIds = [SELECT ID,OpportunityId FROM QUOTE LIMIT 1];
        String Sub = 'Site Readiness and Approve Opening Quotes | Nestlé Coffee Partners x';
        String sapId = '12349';
        paraMeters.add(quIds.Id);
        paraMeters.add(recName);
        paraMeters.add(toAddress);
        paraMeters.add(ccAddress);
        paraMeters.add(Sub);
        paraMeters.add(sapId);
        paraMeters.add(quIds.OpportunityId);
        flowinputId.add(paraMeters);
        Test.startTest();
        ActivateSiteReadiness.activateController(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]); 
    }
    
    @isTest
    static void sendSyncWithPortalQuoteTest(){
      List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        String recName = 'Please Ignore';
        String toAddress = 'arjun.acharya@nestle.com, test.invalid@nestle.com';
        String ccAddress = 'test.invalid@nestle.com.invalid';
        quote quIds = [SELECT ID,OpportunityId FROM QUOTE LIMIT 1];
        String Sub = 'Approve Opening Quotes | Nestlé Coffee Partners x';
        paraMeters.add(recName);
        paraMeters.add(toAddress);
        paraMeters.add(Sub);
        paraMeters.add(ccAddress);
        paraMeters.add(quIds.OpportunityId);
        paraMeters.add(quIds.Id);
        flowinputId.add(paraMeters);
        Test.startTest();
        SyncWithPortalQuote.sendSyncWithPortalQuote(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]);  
    }
    
}