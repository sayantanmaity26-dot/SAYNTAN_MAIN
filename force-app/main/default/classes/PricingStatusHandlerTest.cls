/**
*    @author :  Cognizant Technology solutions  
*    @description : This test class is designed to ensure code coverage for the OpportunityPricingStatusHandler, QuotePricingStatusHandler, and OrderPricingStatusHandler classes.
*	 @lastmodified : 04/17/2025
*/
@isTest
public class PricingStatusHandlerTest {
    @testSetup
    static void setup() {
        // Create a test account
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Account testAccount = new Account(Name = 'Test Account',Account_Type__c='SAP Account',DBA_Name__c='Tester',Price_Group__c='UJ',Segment__c='0611',IndustryCode__c='061116',Route_To_Market__c='Unknown',Banner__c='B0001',FSM__c='FSM9999',SAP_Ext_ID__c='12349465',BillingStreet='TestSAP Street',RecordTypeId = AccRTId,Pricing_Notes__c='Aramark SBC RG ONLY - BB');
        insert testAccount;

        // Create test opportunities
        List<Opportunity> opportunities = new List<Opportunity>();
        for (Integer i = 0; i < 5; i++) {
            Opportunity opp = new Opportunity(Name = 'Test Opportunity ', StageName = 'Target', CloseDate = Date.today().addDays(30), AccountId = testAccount.Id);
            opportunities.add(opp);
        }
        insert opportunities;

        // Create a test opportunity for quotes
        Opportunity testOpportunity = new Opportunity(Name = 'Test Opportunity for Quotes', StageName = 'Prospecting',Pricebook2Id = standardPricebook.Id, CloseDate = system.today(), AccountId = testAccount.Id, Pricing_Status__c='Ready');
        insert testOpportunity;

        // Create test quotes with the required OpportunityId field populated
        List<Quote> quotes = new List<Quote>();
        for (Integer i = 0; i < 5; i++) {
            Quote qu = new Quote(Name = 'Test Quote ', Status = 'Draft', OpportunityId = testOpportunity.Id,PriceBook2Id=standardPricebook.Id,Pricing_Status__c ='Ready');
            quotes.add(qu);
        }
        insert quotes;

        // Create test orders with the required Account field populated
        List<Order> orders = new List<Order>();
        for (Integer i = 0; i < 5; i++) {
            Order ord = new Order(Name = 'Test Order ', EffectiveDate = System.Today(), Status = 'Draft', AccountId = testAccount.Id,PriceBook2Id = standardPricebook.Id);
            orders.add(ord);
        }
        insert orders;
    }

    @isTest
    static void testOpportunityPricingStatusHandler() {
        List<Opportunity> opportunities = [SELECT Id FROM Opportunity LIMIT 5];
        List<Id> opportunityIds = new List<Id>();
        for (Opportunity opp : opportunities) {
            opportunityIds.add(opp.Id);
        }

        Test.startTest();
        OpportunityPricingStatusHandler.handlePricingError(opportunityIds);
        Test.stopTest();
    }

    @isTest
    static void testOrderPricingStatusHandler() {
        List<Order> orders = [SELECT Id FROM Order LIMIT 5];
        List<Id> orderIds = new List<Id>();
        for (Order ord : orders) {
            orderIds.add(ord.Id);
        }

        Test.startTest();
        OrderPricingStatusHandler.handlePricingError(orderIds);
        Test.stopTest();
    }

    @isTest
    static void testQuotePricingStatusHandler() {
        List<Quote> quotes = [SELECT Id FROM Quote LIMIT 5];
        List<Id> quoteIds = new List<Id>();
        for (Quote qu : quotes) {
            quoteIds.add(qu.Id);
        }

        Test.startTest();
        QuotePricingStatusHandler.handlePricingError(quoteIds);
        Test.stopTest();
    }
}