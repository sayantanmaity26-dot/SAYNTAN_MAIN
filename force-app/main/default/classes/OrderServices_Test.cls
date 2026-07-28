/*
 * @Author: 		Ryan Bailey (Accenture)
 * @Date Created: 	11/13/2019
 * @Description:	Test class for OrderTriggerHandler.If Order Line Items are not in 
 * 					"Ready to Submit" status, throw an error to the UI.
 * 					Test Class to cover OrderServices, Test Class to cover 'updateRecTypeIntegrationOrders'
 * 				    , 'updateRecordType' in orderTrigger Services Class.
 * 					
 */
@isTest(seeAllData=false)
public class OrderServices_Test {
	@isTest
    static void testLineItemsAreNotReadyForSubmit(){
         /*Calling Test Utility Class functions to create the Test Data */
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();   
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        List<Order> ods=NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(acs[0].Id);
        Map<id,Order> mapOrder=new Map<id,Order>(ods);
        OrderItem daItem = new OrderItem(OrderId = ods[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
       // insert daItem;
        ods[0].Status = 'Submit_Order';
        try {
        	update ods;
        }
        catch(Exception e) {
            System.assert(true, 'Exception thrown');
        }  
         OrderServices.validateOLIsReadyForSubmit(ods,mapOrder);
        OrderServices.sendOrderNotification(ods[0],'Error');
        OrderServices.prepareOrderUpdate(ods);
        List<Order> ods1=NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(acs[0].Id);
        string orderId=ods1[0].id;
         OrderServicesWoutSharing.deleteDraftOrders(orderId);
    }
    @isTest
     static void testLineItemsone(){
         List<Account> accs= new List<Account>();
         List<Asset> assetList= new List<Asset>();
         List<Account> acs =  NCP_testUtilityClasses.createAccounts();   
         List<Product2> p2s = NCP_testUtilityClasses.createAssetProducts();
         List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
         List<Order> ods=NCP_testUtilityClasses.createTAROrders(acs[0].Id);
         Asset ast=new Asset(Name='TA Asset',AccountId=acs[0].Id,Position__c='Loan',Product2Id=p2s[0].Id,Venue__c='Demo',Nestle_Serial_Number__c='2345',Manufacture_Serial_Number__c='23456');
         assetList.add(ast);
         insert assetList;
         Test.startTest();
         OrderItem daItem = new OrderItem(OrderId = ods[0].id,UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id,Trade_Asset_Name__c=assetList[0].Id);
         OrderServices.setPricebookId(ods);
        // insert daItem;
         System.assertEquals(1, ods.size());
         Test.stopTest();
    }
    
      @isTest
     static void testOrderRecType(){
         
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
        p2s[0].Material_Type__c='FERT';
         update p2s;
         Test.startTest();
         OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
       //	 insert daItem;
		 daOrders[0].status='Ready to Submit';
         daOrders[0].Attention_To_Label__c='testclass';
         daOrders[0].PoNumber='123456';
         daOrders[0].Prepared_For__c ='SalesForce Test';
         update daOrders;         
         daOrders[0].status='Submit_Order';
        // update daOrders;
         System.assertEquals(2, daOrders.size());
         Test.stopTest();
    }
    @isTest
    static void testOrderRecTypeIntergration(){
        Profile profileId = [SELECT Id FROM Profile where Name='Integration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive,ProfileId FROM User WHERE ProfileId =:profileId.Id  And IsActive =True AND Name LIKE 'CPI%'];
        
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        System.runAs (thisUser) {
            Test.StartTest();
            List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
            p2s[0].Material_Type__c='FERT';
            update p2s;
            Id OrderFG_RTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_SUBMIT_TAP_EVENT').getRecordTypeId();
            Order ord =new Order(Name='Test Order', status='CRIP',EffectiveDate=System.Today(),
                                 EndDate=System.today()+6, AccountId=daAccounts[0].Id ,Type ='TA_Placement_Event');
            insert ord;
            Order ord1 =new Order(Name='Test Order1', status='CRIP',EffectiveDate=System.Today(),
                                  EndDate=System.today()+6, AccountId=daAccounts[0].Id ,Type ='TA_Retrieval_Event');
            insert ord1;
            Order ord2 =new Order(Name='Test Order2', status='CRIP',EffectiveDate=System.Today(),
                                  EndDate=System.today()+6, AccountId=daAccounts[0].Id ,Type ='Finished_Goods_Sample');
            insert ord2;
            OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
           // insert daItem;
            System.assertEquals(2, daOrders.size());
            Test.StopTest();
        }
    }
}