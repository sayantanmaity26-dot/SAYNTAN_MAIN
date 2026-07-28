/**
* Class Name: InvocableSendMailTest
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Test class for the ActivateSiteReadiness,SyncWithPortalQuote.
*/
@isTest(seeAllData=false)
private class InvocableSendMailTest {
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
    static void flowMethodTest(){
        List<List<String>> flowParaMeter = new List<List<String>>();
        List<String> oppIds =  new List<String>();
        Opportunity oppRec =  [SELECT Id FROM Opportunity LIMIT 1];
        oppRec.Recipient_Email__c = 'test.abc@abc.com,test2.abc@abc.com';
        oppRec.Recipient_Name__c = 'Arjun';
        update oppRec;
        oppIds.add(oppRec.Id);
        OppIds.add('Preinstallation Checklist Signature');
        flowParaMeter.add(OppIds);
        Test.startTest();
        InvocableSendMail.flowMethod(flowParaMeter);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]);  
    }
    @isTest 
    static void flowMethodCommunicationTest(){
        List<List<String>> flowParaMeter = new List<List<String>>();
        List<String> oppIds =  new List<String>();
        Opportunity oppRec =  [SELECT Id FROM Opportunity LIMIT 1];
        oppRec.Recipient_Email__c = 'test.abc@abc.com,test2.abc@abc.com';
        oppRec.Recipient_Name__c = 'Arjun';
        update oppRec;
        oppIds.add(oppRec.Id);
        OppIds.add('Customer Communication about Scheduled Installation and Training');
        flowParaMeter.add(OppIds);
        Test.startTest();
        InvocableSendMail.flowMethod(flowParaMeter);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]);  
    }
    @isTest 
    static void flowMethodUploadTestTest(){
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        
        List<List<String>> flowParaMeter = new List<List<String>>();
        List<String> oppIds =  new List<String>();
        Opportunity oppRec =  [SELECT Id FROM Opportunity LIMIT 1];
        oppRec.Recipient_Email__c = 'test.abc@abc.com,test2.abc@abc.com';
        oppRec.Recipient_Name__c = 'Arjun';
        update oppRec;
        oppIds.add(oppRec.Id);
        OppIds.add('Upload Site Photo(s) | Nestlé Professional Solutions');
        OppIds.add(thisUser.Id);
        OppIds.add('Upload Site Photo(s) | Nestlé Professional Solutions');
        OppIds.add('Upload Site Photo(s) | Nestlé Professional Solutions');
        OppIds.add([SELECT Id, CustomNotifTypeName FROM CustomNotificationType LIMIT 1].Id);
        flowParaMeter.add(OppIds);
        Test.startTest();
        InvocableSendMail.flowMethod(flowParaMeter);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]);  
    }
}