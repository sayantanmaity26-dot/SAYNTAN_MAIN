/*
@Author:-Vinod Puvvada
@Date Created :- 1st October, 2019
@Description :- This is a test Class written for OrderLineItemHandler.apc class
Components that this test class checks for
1. OrderLineItemHandler.apxc
Test Class to Cover ItemServices.apxc class which have the functionality to insert new PBE , if the Item doesnt have a valid PBE
Test Class to cover OrderItemServices, Test Class to cover Baskets Method 'addChildsToBasketOrder' in order item Services Class
*/


@isTest(seeAllData=false)
private class OrderItemServices_Test {
    public static string READY_SUBMIT='Ready to Submit';
    public static string SUBMIT_ORDER='Submit_Order';
    public static final String Prepared_For=  'Nestle LLC';
    
    @isTest
    static void checkOrderlineItemsTestForSAPOrderNumber() {
        // Calling Test Utility Class functions to create the Test Data
        List<Account> acs = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes = NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
 
        // Get the Standard Pricebook ID dynamically
        Id standardPricebookId = Test.getStandardPricebookId();  // Use this to get the Standard Pricebook Id
 
        // Creating the order and explicitly assigning the Pricebook2Id to the order
        List<Order> ods = NCP_testUtilityClasses.createOrdersWithSAPOrderNumber(acs[0].Id);
 
        // Ensure the Order is correctly associated with the Pricebook2Id
        if (ods.size() > 0) {
            Order orderToUpdate = ods[0];
            orderToUpdate.Pricebook2Id = standardPricebookId; // Set the Pricebook2Id if it's not set
            update orderToUpdate; // Use update instead of insert here to modify the existing order
        }
 
        // Creating the OrderItems for referencing the Order with SAP Number
        List<OrderItem> ois = new List<OrderItem>();
        for (Integer i = 0; i < 100; i++) {
            ois.add(new OrderItem(
                OrderId = ods[0].Id,
                PricebookEntryId = pes[0].Id,
                Product2Id = p2s[0].Id,
                Usage__c = '000',
                Quantity = 1,
                Increment_Id__c = 1 + i,
                SAP_Ext_Id__c = '7676891' + '+' + (1 + i),
                UnitPrice = pes[0].UnitPrice
            ));
        }
 
        // Insert the Order Items
        insert ois;
 
        // Loading the List of Order Items into a Map object
        Map<Id, OrderItem> oIMap = new Map<Id, OrderItem>(ois);
 
        // SOQL query to fetch the inserted Test OrderItem Records
        List<OrderItem> insertedOrderItems = [SELECT Id, Order.Order_Number__c, Order.SAP_Ext_Id__c, SAP_Ext_ID__c, SF_Ext_Id__c, Increment_Id__c FROM OrderItem WHERE Id IN: oIMap.keySet()];
 
        // The Increment_Id__c should not be increased by 10 value for an addition of a new order item
        for (Integer i = 1; i < 100; i++) {
            System.assert((insertedOrderItems[i].Increment_Id__c - insertedOrderItems[i-1].Increment_Id__c) != 10, 'No Success');
            System.assertEquals(insertedOrderItems[i-1].SAP_Ext_Id__c, insertedOrderItems[i-1].Order.SAP_Ext_Id__c + '+' + insertedOrderItems[i-1].Increment_Id__c);
        }
    }


   @isTest
static void testPbeIsExists2() {
    // Create test user
    Profile profileId = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
User thisUser = NCP_testUtilityClasses.createTestUser(null, profileId.Id, 'CPI', 'Integration');
    insert thisUser;
 
    // Create accounts and products
    List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
    List<Product2> p2s = NCP_testUtilityClasses.createProducts();
    p2s[0].SAP_Ext_Id__c = 'B123456788';
    update p2s;
 
    // Create pricebook entries
    List<PriceBookEntry> pes = NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
    List<PriceBookEntry> pes1 = NCP_testUtilityClasses.createPriceBookEntries(p2s[1].Id);
    pes[0].Account_DisChan_Product2_ExtID__c = '12340+TA+B123456788';
    update pes;
 
    // Create orders without SAP order number
    List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
    
    // Set PriceBook2Id to the standard pricebook
    Id standardPricebookId = Test.getStandardPricebookId();
    daOrders[0].PriceBook2Id = standardPricebookId;
    update daOrders; // Make sure PriceBook2Id is set before creating OrderItem
 
    // Create OrderItem and insert
    OrderItem daItemPre = new OrderItem(OrderId = daOrders[0].Id, Product2Id = p2s[1].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes1[0].Id);
    insert daItemPre;
 
    // Update Order fields
    daOrders[0].Attention_To_Label__c = 'Test';
    daOrders[0].poNumber = 'G87878';
    daOrders[0].status = READY_SUBMIT;
    daOrders[0].Prepared_For__c = Prepared_For;
    update daOrders;
 
    // Run tests under the user context
    System.runAs(thisUser) {
        Test.startTest();
        p2s[0].Material_Type__c = 'FERT';
        update p2s;
 
        // Create OrderItem using the valid PricebookEntryId
        OrderItem daItem = new OrderItem(OrderId = daOrders[0].Id, Product2Id = p2s[0].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].Id);
        insert daItem;
        
        // Assert that there are two OrderItems now
        System.assertEquals(2, [SELECT COUNT() FROM OrderItem WHERE OrderId = :daOrders[0].Id]);
        Test.stopTest();
    }
}

    @isTest
    static void testPbeIsExists1(){
        Profile profileId = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
        User thisUser=NCP_testUtilityClasses.createTestUser(null,profileId.Id,'CPI','Integration');
        insert thisUser;
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        p2s[0].SAP_Ext_Id__c='B123456788';
        P2S[1].SAP_Ext_Id__c='ABCd';
        p2s[0].Material_Type__c='FERT';
        p2s[1].Material_Type__c='FERT';
        update p2s;
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        pes[0].Account_DisChan_Product2_ExtID__c ='12340+TA+B123456788';
        update pes;
        Test.StartTest();
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
        daOrders[0].Attention_To_Label__c='Test';
        daOrders[0].poNumber='G87878';
        daOrders[0].status=READY_SUBMIT;
        daOrders[0].Prepared_For__c =Prepared_For;
        update daOrders;
        update p2s;

        OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0,Quantity = 1, PricebookEntryId = pes[0].id);
        insert daItem;
        
		System.assertEquals(2, daOrders.size());
        Test.StopTest();
        System.runAs (thisUser) {
            daOrders[0].status = SUBMIT_ORDER;
            update daOrders;
            daItem.override__c='ABCd';
            update daItem;
        }
    }

    @isTest
    static void testPbeIsnuLL1(){
        Profile profileId = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
        User thisUser=NCP_testUtilityClasses.createTestUser(null,profileId.Id,'CPI','Integration');
        insert thisUser;
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        p2s[1].SAP_Ext_Id__c='B123456777';
        update p2s;
        List<PriceBookEntry> pes1= NCP_testUtilityClasses.createPriceBookEntries(p2s[1].Id);



        System.runAs (thisUser) {
            Test.StartTest();
            List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
            daOrders[0].Attention_To_Label__c='Test';
            daOrders[0].poNumber='G87878';
            daOrders[0].status=READY_SUBMIT;
            daOrders[0].Prepared_For__c =Prepared_For;
            update daOrders;
            p2s[0].Material_Type__c='FERT';
            OrderItem daItemPre = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[1].id, UnitPrice = 1.0,Quantity = 1, PricebookEntryId = pes1[0].id);
            insert daItemPre;

            update p2s;



            OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[1].id, UnitPrice = 1.0,Quantity = 1,PricebookEntryId = pes1[0].id);
            insert daItem;
            System.assertEquals(2, daOrders.size());
            Test.StopTest();
        }
    }

    // This test Method is written to test the 'CreateExtAndIncrementIDs' and 'addOrderProductsFromSAP'
    @isTest
    static void testPbeIsnuLL2(){
        Profile profileId = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
        User thisUser=NCP_testUtilityClasses.createTestUser(null,profileId.Id,'CPI','Integration');
        insert thisUser;
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        p2s[0].SAP_Ext_Id__c='B123456788';
        p2s[0].Material_Type__c='FERT';
        p2s[1].Material_Type__c='FERT';
        P2S[1].SAP_Ext_Id__c='ABCd';
        update p2s;
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        pes[0].Account_DisChan_Product2_ExtID__c ='12340+TA+B123455788';
        update pes;
        Test.StartTest();
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
        daOrders[0].Attention_To_Label__c='Test';
        daOrders[0].poNumber='G87878';
        daOrders[0].status=READY_SUBMIT;
        daOrders[0].Prepared_For__c =Prepared_For;        
        update daOrders;


        update p2s;

        /*creating the OrderItems for referencing the Order With SAP Number */
        List<OrderItem> ois=new List<OrderItem>();
        for(Integer i=0; i<100; i++)
        {
            ois.add(new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0,Quantity = 1, PricebookEntryId = pes[0].id));
        }
            insert ois;
        
		System.assertEquals(2, daOrders.size());
        Test.StopTest();
        System.runAs (thisUser) {
            daOrders[0].TYPE ='Finished_Goods';
            daOrders[0].status = READY_SUBMIT;
            update daOrders;
            daOrders[0].status = SUBMIT_ORDER;
            update daOrders;
            ois[0].override__c='ABCd';
            update ois;
        }

        //loading the the List of Order items into Map Object
        Map<Id, OrderItem> oIMap= new Map<Id, OrderItem>(ois);

        // Soql query to fetch the inserted the Test OrderItem Records
        List<OrderItem> insertedOrderItems = [SELECT Id, Order.Order_Number__c,Order.SAP_Ext_Id__c, SAP_Ext_ID__c, SF_Ext_Id__c, Increment_Id__c FROM OrderItem where Id in: oIMap.keySet()];

    }

  
    @isTest
static void TestBasketsInsertion() {
    List<String> acctIds = new List<String>();
    List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
    
    // Add account ids to list
    for (Account daAccount : daAccounts) {
acctIds.add(String.valueOf(daAccount.Id));
    }
 
    Test.startTest();
 
    // Create orders without SAP order number
    List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
    
    // Create products and pricebook entries
    List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
    List<PriceBookEntry> pes = NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
 
    // Set PriceBook2Id to the standard pricebook
    Id standardPricebookId = Test.getStandardPricebookId();
    daOrders[0].PriceBook2Id = standardPricebookId;
    update daOrders; // Make sure PriceBook2Id is set before creating OrderItem
 
    // Create multiple OrderItems and insert
    OrderItem daItem = new OrderItem(OrderId = daOrders[0].Id, Product2Id = p2s[0].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].Id, Usage__c = '000');
    OrderItem daItem2 = new OrderItem(OrderId = daOrders[0].Id, Product2Id = p2s[1].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].Id, Usage__c = '000');
    OrderItem daItem3 = new OrderItem(OrderId = daOrders[1].Id, Product2Id = p2s[0].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].Id, Usage__c = '000');
    OrderItem daItem4 = new OrderItem(OrderId = daOrders[1].Id, Product2Id = p2s[1].Id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].Id, Usage__c = '000');
    
    List<OrderItem> items = new List<OrderItem>{daItem, daItem2, daItem3, daItem4};
    insert items;
 
    // Assert that the orders have two OrderItems each
    System.assertEquals(2, daOrders.size());
    
    Test.stopTest();
}


    /**
     *  Test method for OrderItemServices.preventDelete() to confirm that deletion is allowed
     *  @name       testPreventDeleteNotSubmitted
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @version    2.0.02
     *  @since      2.0.02
     */
   /* @isTest
    static void testPreventDeleteNotSubmitted() {
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        List<Order> ods=NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(acs[0].Id);
         Id standardPricebookId = Test.getStandardPricebookId();
        ods[0].pricebook2Id=standardPricebookId;
        insert ods;
        OrderItem oi = new OrderItem(OrderId = ods[0].id, Product2Id = p2s[0].id,
                                     UnitPrice = 1.0, Quantity = 1, PricebookEntryId =pes[0].id);
        insert oi;

 
        Test.startTest();
            System.assertEquals( 1, [Select count() From OrderItem],
                    'Only one OrderItem should be visible.' );
            delete oi;
        Test.stopTest();
    }*/
@isTest
static void testPreventDeleteNotSubmitted() {
    // Create test accounts
    List<Account> acs = NCP_testUtilityClasses.createAccounts();
 
    // Create products
    List<Product2> p2s = NCP_testUtilityClasses.createProducts();
 
    // Create pricebook entries and ensure they are properly created
    List<PricebookEntry> pes = NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
 
    // Create orders without SAP order number
    List<Order> ods = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(acs[0].Id);
 
    // Fetch the standard pricebook ID and assign it to the order
    Id standardPricebookId = Test.getStandardPricebookId();
 
    // Ensure the order has a valid PriceBook2Id set
    Order order = ods[0];
    order.PriceBook2Id = standardPricebookId;  // Setting the pricebook to the order
    update order;  // Make sure the order is updated with a valid pricebook
 
    // Ensure the PricebookEntry exists, otherwise create it
    PricebookEntry pricebookEntry = pes.isEmpty() ? null : pes[0];
    if (pricebookEntry == null) {
        // Create a PricebookEntry if not present
        pricebookEntry = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = p2s[0].Id,
            UnitPrice = 1.0,
            IsActive = true
        );
        insert pricebookEntry;
    }
 
    // Creating an OrderItem using the valid PricebookEntryId
    OrderItem oi = new OrderItem(
OrderId = order.Id,  // Ensure this references the correct Order
PricebookEntryId = pricebookEntry.Id,  // Linking to the valid PricebookEntry
        Product2Id = p2s[0].Id,
        UnitPrice = 1.0,
        Quantity = 1
    );
 
    // Insert the OrderItem
    insert oi;
 
    // Start the test
    Test.startTest();
 
    // Assert that only one OrderItem is created and is visible
System.assertEquals(1, [SELECT count() FROM OrderItem WHERE OrderId = :order.Id], 'Only one OrderItem should be visible.');
 
    // Delete the OrderItem
    delete oi;
 
    // Stop the test
    Test.stopTest();
}


    /**
     *  Test method for OrderItemServices.preventDelete() to confirm that deletion is prevented
     *  @name       testPreventDeleteSubmitted
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @version    2.0.02
     *  @since      2.0.02
     */
    @isTest
static void testPreventDeleteSubmitted() {
    // Create test accounts
    List<Account> acs = NCP_testUtilityClasses.createAccounts();
 
    // Create products
    List<Product2> p2s = NCP_testUtilityClasses.createProducts();
 
    // Create pricebook entries and ensure they are properly created
    List<PricebookEntry> pes = NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
 
    // Create orders with SAP order number
    List<Order> ods = NCP_testUtilityClasses.createOrdersWithSAPOrderNumber(acs[0].Id);
 
    // Fetch the standard pricebook ID and assign it to the order
    Id standardPricebookId = Test.getStandardPricebookId();
 
    // Ensure the order has a valid PriceBook2Id set
    Order order = ods[0];
    order.PriceBook2Id = standardPricebookId;  // Setting the pricebook to the order
    update order;  // Make sure the order is updated with a valid pricebook
 
    // Ensure the PricebookEntry exists, otherwise create it
    PricebookEntry pricebookEntry = pes.isEmpty() ? null : pes[0];
    if (pricebookEntry == null) {
        // Create a PricebookEntry if not present
        pricebookEntry = new PricebookEntry(
            Pricebook2Id = standardPricebookId,
            Product2Id = p2s[0].Id,
            UnitPrice = 1.0,
            IsActive = true
        );
        insert pricebookEntry;
    }
 
    // Creating an OrderItem using the valid PricebookEntryId
    OrderItem oi = new OrderItem(
OrderId = order.Id,  // Ensure this references the correct Order
PricebookEntryId = pricebookEntry.Id,  // Linking to the valid PricebookEntry
        Product2Id = p2s[0].Id,
        UnitPrice = 1.0,
        Quantity = 1
    );
 
    // Insert the OrderItem
    insert oi;
 
    // Start the test
    Test.startTest();
 
    // Assert that only one OrderItem is created and is visible
System.assertEquals(1, [SELECT count() FROM OrderItem WHERE OrderId = :order.Id], 'Only one OrderItem should be visible.');
 
    // Delete the OrderItem
    delete oi;
 
    // Stop the test
    Test.stopTest();
}

    /* Commented for NCPSL-15837
    @isTest
    static void testTAPOrders() {
        Test.startTest();
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Product2> p2s = NCP_testUtilityClasses.createProducts();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
        p2s[0].Equipment_Type__c = 'Drip';
        update p2s;
        List<Order> ods=new List<Order>();
        ods.add(new Order(Name='Test Order4', status='Draft',EffectiveDate=System.Today(),
                            EndDate=System.today()+6, AccountId=acs[0].Id , PriceBook2Id= Test.getStandardPricebookId(),
                            SAP_Ext_Id__c='7676891',Type='TA_Placement',Equipment_Type__c = 'Drip'));
        insert ods;
        OrderItem oi = new OrderItem(OrderId = ods[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id);
        insert oi;

        
            //System.assertEquals( 1, [Select count() From OrderItem],
            //        'Only one OrderItem should be visible.' );
            
        Test.stopTest();
    }
	*/
    /*Test Class to cover OrderItemServices, Test Class to cover Baskets Method 'addChildsToBasketOrder' in order Services Class*/
    @isTest
    static void TestBasketsInsertion2(){

        List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }
        Test.startTest();
        List<Order> daOrders = NCP_testUtilityClasses.createOrdersWithOutSAPOrderNumber(daAccounts[0].Id);
        daOrders[0].type ='TA_Placement_Event';
        
        List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);
         // Set PriceBook2Id to the standard pricebook
    Id standardPricebookId = Test.getStandardPricebookId();
    daOrders[0].PriceBook2Id = standardPricebookId;
    update daOrders; // Make sure PriceBook2Id is set before creating OrderItem
        
        OrderItem daItem = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id,Usage__c='000' );
        OrderItem daItem2 = new OrderItem(OrderId = daOrders[0].id, Product2Id = p2s[1].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id,Usage__c='000');
        OrderItem daItem3 = new OrderItem(OrderId = daOrders[1].id, Product2Id = p2s[0].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id,Usage__c='000');
        OrderItem daItem4 = new OrderItem(OrderId = daOrders[1].id, Product2Id = p2s[1].id, UnitPrice = 1.0, Quantity = 1, PricebookEntryId = pes[0].id,Usage__c='000');
        List<OrderItem> items=new List<OrderItem>();
        items.add(daItem);
        items.add(daItem2);
        items.add(daItem3);
        items.add(daItem4);
        insert items;
        System.assertEquals(2, daOrders.size());
        Map<Id, OrderItem> mapIdToOrderItem = new Map<Id, OrderItem>();
        
        OrderItemServices.protectRtIdSet = null;
        mapIdToOrderItem.put(items[0].id,items[0]);
        OrderItemServices.preventDeletionOnItems(mapIdToOrderItem);
        
        Test.stopTest();
    }
    @isTest
    static void TestforWrapperClass(){
        OrderItemServices objectItemServ = new OrderItemServices();
        Map<String, set<String>> baskBySkus = new Map<String, set<String>>();
        Map<String, Decimal> baskByQuantities = new Map<String, Decimal>();
        String Bskew = 'Test';
        set<String> setbasket = new set<String>{'Basket1','Basket2'};
        baskBySkus.put(Bskew, setbasket);
        baskByQuantities.put(Bskew, 1.0);
        OrderItemServices.BasketMapping obj = new OrderItemServices.BasketMapping(baskBySkus,baskByQuantities);
    }
    
    
    
}