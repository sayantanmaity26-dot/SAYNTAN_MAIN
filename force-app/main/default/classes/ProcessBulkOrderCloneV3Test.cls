/*
 * @Author: 		Ryan Bailey (Accenture)
 * @Date Created: 	11/26/2019
 * @Description:	Test class for BulkOrderCone.  
 * 
 */

@isTest(seeAllData=false)
public class ProcessBulkOrderCloneV3Test {
	
   
    @isTest
    static void testSetAccountList(){
        List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        system.debug('<<p2s>>'+p2s);
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
        daOrders[0].Pricebook2Id = test.getStandardPriceBookId();
        update daOrders[0];
        OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
        insert daItem;

        Test.startTest();
            ProcessBulkOrderCloneV3.processClone(acctIds, String.valueOf(daOrders[0].id));
        	System.assertEquals(2, daOrders.size());
        Test.stopTest();
        
    }
    @isTest
    static void testSetAccountList2(){
        List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }        
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumberType(daAccounts[0].Id);
        daOrders[0].Pricebook2Id = test.getStandardPriceBookId();
        update daOrders[0];
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
        insert daItem;

        Test.startTest();
            ProcessBulkOrderCloneV3.processClone(acctIds, String.valueOf(daOrders[0].id));
        	System.assertEquals(1, daOrders.size());
        Test.stopTest();
        
    }
    @isTest
    static void testSetAccountList3(){
        List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }        
        Id OrderTAP_RTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_DRAFT_TAP_ORDER').getRecordTypeId();
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumberType(daAccounts[0].Id);
        daOrders[0].RecordTypeId=OrderTAP_RTId;
        daOrders[0].type='TA_Placement';
        Update daOrders[0];
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);

        Test.startTest();
            ProcessBulkOrderCloneV3.processClone(acctIds, String.valueOf(daOrders[0].id));
        	System.assertEquals(1, daOrders.size());
        Test.stopTest();
        
    }
    /**************** Addded on 01/07/2021 As part of the ticket NCPSL-14853(R3.1.03) *******************/
    @isTest
    static void testSetAccountList4(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        Account a = new Account(); 
        a.Name   ='FS USD USA List Price';
        a.DBA_Name__c='Tester';
        a.Price_Group__c='UJ';
        a.Pricing_Notes__c='Aramark SBC RG ONLY - BB';
        a.Segment__c='0611';
        a.IndustryCode__c='061113';
        a.FSM__c= 'FSM9999';
        a.FSM_End_Date__c= System.Today()+2;
        a.FSM_Start_Date__c= System.Today() ;
        a.Route_To_Market__c='Direct Only';
        a.Banner__c='B0001';
        a.SAP_Ext_ID__c='1234';
        a.BillingStreet='TestSAP Street';
        a.Account_Type__c='SAP Account';
        a.RecordTypeId = AccRTId;
        insert a;
        
        daAccounts.add(a);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }        
        Id OrderTAP_RTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_Submitted_TAP_Order').getRecordTypeId();
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithSAPOrderNumber(daAccounts[0].Id);
        daOrders[0].RecordTypeId=OrderTAP_RTId;
        daOrders[0].type='TA_Placement';
        daOrders[0].status = 'Ready to Submit';
        Update daOrders[0];
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        
        Test.startTest();
        ProcessBulkOrderCloneV3.processClone(acctIds, String.valueOf(daOrders[0].id));
        System.assertEquals(1, daOrders.size());
        Test.stopTest();
    }
  
    /**************** End Of Addition **************************/
}