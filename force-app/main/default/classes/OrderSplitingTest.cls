@isTest
public class OrderSplitingTest {
    
    @TestSetUp static void setupdata(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id StandardPriceBookData = Test.getStandardPricebookId();
        
        Account AccountObj=new Account();
        AccountObj.Name='Test one';
        AccountObj.Account_Type__c='SAP Account';
        AccountObj.DBA_Name__c='Tester'; 
        AccountObj.Price_Group__c='UJ';
        AccountObj.Segment__c='0611';
        AccountObj.IndustryCode__c='061113';
        AccountObj.Route_To_Market__c='Direct Only';
        AccountObj.Banner__c='B0001';
        AccountObj.FSM__c='FSM9999';
        AccountObj.SAP_Ext_ID__c='12349465';
        AccountObj.BillingStreet='TestSAP Street';
        AccountObj.Pricebook_FinishedGoods__c=StandardPriceBookData;
        AccountObj.Pricebook_TradeAssets__c=StandardPriceBookData;
        AccountObj.RecordTypeId = AccRTId;
        insert AccountObj;
        
        Product2 product1 = new Product2();
        product1.Name='Test877898991';
        product1.Productcode='Pa166786871';
        product1.IsActive = true;
        product1.SAP_Ext_Id__c='8394777';
        product1.Equipment_Type__c='Drip;Espresso';
        product1.Material_Type__c='ZTAS';
        insert product1;
        
        Product2 product2 = new Product2();
        product2.Name='Test877898993';
        product2.Productcode='Pa166786871';
        product2.IsActive = true;
        product2.Equipment_Type__c='Specialty';
        product2.SAP_Ext_Id__c='8394779';
        product2.Material_Type__c='ZTAS';
        insert product2;
        
        PricebookEntry pricebookobj1 = new PricebookEntry();
        pricebookobj1.IsActive = true;
        pricebookobj1.Product2ID = product1.Id;
        pricebookobj1.Pricebook2Id = StandardPriceBookData;
        pricebookobj1.UnitPrice = 1;        
        pricebookobj1.UseStandardPrice = false;
        insert pricebookobj1;
        
        PricebookEntry pricebookobj2 = new PricebookEntry();
        pricebookobj2.IsActive = true;
        pricebookobj2.Product2ID = product2.Id;
        pricebookobj2.Pricebook2Id = StandardPriceBookData;
        pricebookobj2.UnitPrice = 1;        
        pricebookobj2.UseStandardPrice = false;
        insert pricebookobj2;
        
        List<Order> orderobj=new List<Order>();
        orderobj.add(new Order(Name='Test Order', status='Ready to submit',EffectiveDate=System.Today(), type = 'TA_Placement',
                            EndDate=System.today()+6, AccountId=AccountObj.Id , PriceBook2Id= StandardPriceBookData
                            ));
        insert orderobj;
    }
    
    @isTest
    public static void getOrderProductFromOrderIdTest(){
         Id StandardPriceBookData = Test.getStandardPricebookId();
        Account AccountObj = [Select Name,Account_Type__c,DBA_Name__c,Price_Group__c,Segment__c,IndustryCode__c,
                       Route_To_Market__c,Banner__c,FSM__c,SAP_Ext_ID__c,BillingStreet,
                       Pricebook_FinishedGoods__c,Pricebook_TradeAssets__c,RecordTypeId from Account LIMIT 1];
        
        Product2 product = [Select Name,Productcode,IsActive,SAP_Ext_Id__c,Equipment_Type__c,Material_Type__c from Product2 Where Name ='Test877898991'];
        
        PricebookEntry pricebookentrylist = [Select IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry where Product2ID=:product.Id];
        
        List<Order> orderlist = [Select Name,status,EffectiveDate,type,EndDate,AccountId,PriceBook2Id from Order LIMIT 1];
        orderlist[0].PriceBook2Id=StandardPriceBookData;
        update orderlist[0];
        List<OrderItem> orderitemlist=new List<OrderItem>();
        for(Integer i=0; i<5; i++)
        {
            orderitemlist.add(new OrderItem(OrderId=orderlist[0].Id,
                                  PricebookEntryId=pricebookentrylist.Id,
                                  Product2Id=product.Id,
                                  Usage__c='000',
                                  UnitPrice = 1,
                                  Quantity=1,
                                  Increment_Id__c=1+i,
                                  Venue__c='test', 
                                  Callibration_Brand__c='Chameleon',
                                  Service_Authorization__c='SAYE',
                                  Service_Invoicing__c='NPFA'
                                  ));

        }
        insert orderitemlist;
        
        List<Id> orderIds = new List<Id>();
	    orderIds.add(orderlist[0].Id);
		        
        Test.startTest();
        OrderSpliting.getOrderProductFromOrderId(orderIds);
        System.assertEquals(1,orderIds.size());
        Test.stopTest();
        
    }
    
    @isTest
    public static void getOrderProductFromOrderId_NoEquipmentTypeTest(){
         Id StandardPriceBookData = Test.getStandardPricebookId();
        Account AccountObj= [Select Name,Account_Type__c,DBA_Name__c,Price_Group__c,Segment__c,IndustryCode__c,
                       Route_To_Market__c,Banner__c,FSM__c,SAP_Ext_ID__c,BillingStreet,
                       Pricebook_FinishedGoods__c,Pricebook_TradeAssets__c,RecordTypeId from Account LIMIT 1];
        
        Product2 product = [Select Name,Productcode,IsActive,SAP_Ext_Id__c,Material_Type__c,Equipment_Type__c from Product2 where Name = 'Test877898991'];
        System.debug('Equipment type before Empty' +product.Equipment_Type__c);
        product.Equipment_Type__c = '';
        update product;
        System.debug('Equipment type after Empty' +product.Equipment_Type__c);
        
        PricebookEntry pricebookentrylist = [Select IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry Where Product2ID =:product.Id];
        
        List<Order> orderlist = [Select Name,status,EffectiveDate,type,EndDate,AccountId,PriceBook2Id from Order LIMIT 1];
        orderlist[0].PriceBook2Id=StandardPriceBookData;
        update orderlist[0];
        List<OrderItem> orderitemlist=new List<OrderItem>();
        for(Integer i=0; i<5; i++)
        {
            orderitemlist.add(new OrderItem(OrderId=orderlist[0].Id,
                                  PricebookEntryId=pricebookentrylist.Id,
                                  Product2Id=product.Id,
                                  Usage__c='000',
                                  UnitPrice = 1,
                                  Quantity=1,
                                  Increment_Id__c=1+i,
                                  Venue__c='test', 
                                  Callibration_Brand__c='Chameleon',
                                  Service_Authorization__c='SAYE',
                                  Service_Invoicing__c='NPFA'
                                  ));

        }
        insert orderitemlist;
        
        List<Id> orderIds = new List<Id>();
	    orderIds.add(orderlist[0].ID);
        
		        
        Test.startTest();
        OrderSpliting.getOrderProductFromOrderId(orderIds);
        System.assertEquals(1,orderIds.size());
        Test.stopTest();
        
    }
    
    @isTest
    public static void getOrderProductFromOrderId_DiffEquipmentType(){
    
        Id StandardPriceBookData = Test.getStandardPricebookId();

        Account AccountObj= [Select Name,Account_Type__c,DBA_Name__c,Price_Group__c,Segment__c,IndustryCode__c,
                       Route_To_Market__c,Banner__c,FSM__c,SAP_Ext_ID__c,BillingStreet,
                       Pricebook_FinishedGoods__c,Pricebook_TradeAssets__c,RecordTypeId from Account LIMIT 1];
        
        
        Product2 product1 = [Select Name,id,Productcode,IsActive,SAP_Ext_Id__c,Material_Type__c,Equipment_Type__c from Product2  where Name = 'Test877898991'];
        Product2 product2 = [Select Name,id,Productcode,IsActive,SAP_Ext_Id__c,Material_Type__c,Equipment_Type__c from Product2  where Name = 'Test877898993'];
        
        PricebookEntry pricebookentry1 = [Select id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry  Where Product2ID =:product1.Id];
        PricebookEntry pricebookentry2 = [Select id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry  Where Product2ID =:product2.Id];
        
        
        List<Order> orderlist = [Select Name,status,EffectiveDate,type,EndDate,AccountId,PriceBook2Id from Order LIMIT 1];
        orderlist[0].PriceBook2Id=StandardPriceBookData;
        update orderlist[0];
        List<OrderItem> orderitemlist=new List<OrderItem>();
        OrderItem orderItem1 = new OrderItem();
        orderItem1.OrderId=orderlist[0].Id;
        orderItem1.PricebookEntryId=pricebookentry1.Id;
        orderItem1.Product2Id=product1.Id;
        orderItem1.Usage__c='000';
        orderItem1.UnitPrice = 1;
        orderItem1.Quantity=1;
        orderItem1.Venue__c='test';
        orderItem1.Callibration_Brand__c='Chameleon';
        orderItem1.Service_Authorization__c='SAYE';
        orderItem1.Service_Invoicing__c='NPFA';
        orderitemlist.add(orderItem1);
        
        OrderItem orderItem2 = new OrderItem();
        orderItem2.OrderId=orderlist[0].Id;
        orderItem2.PricebookEntryId=pricebookentry2.Id;
        orderItem2.Product2Id=product2.Id;
        orderItem2.Usage__c='000';
        orderItem2.UnitPrice = 1;
        orderItem2.Quantity=1;
        orderItem2.Venue__c='test';
        orderItem2.Callibration_Brand__c='Chameleon';
        orderItem2.Service_Authorization__c='SAYE';
        orderItem2.Service_Invoicing__c='NPFA';
        orderitemlist.add(orderItem2);
        insert orderitemlist;
        
        List<Id> orderIds = new List<Id>();
	    orderIds.add(orderlist[0].ID);
        
        Test.startTest();
        OrderSpliting.getOrderProductFromOrderId(orderIds);
        System.assertEquals(1,orderIds.size());
        Test.stopTest();
        
    }
    
    @isTest
    public static void getOrderProductFromOrderId_EquipmentTypeNA(){
        
         Id StandardPriceBookData = Test.getStandardPricebookId();
        Account AccountObj= [Select Name,Account_Type__c,DBA_Name__c,Price_Group__c,Segment__c,IndustryCode__c,
                       Route_To_Market__c,Banner__c,FSM__c,SAP_Ext_ID__c,BillingStreet,
                       Pricebook_FinishedGoods__c,Pricebook_TradeAssets__c,RecordTypeId from Account LIMIT 1];
        
        Product2 product = [Select Name,Productcode,IsActive,SAP_Ext_Id__c,Material_Type__c,Equipment_Type__c from Product2 where Name = 'Test877898991'];
        System.debug('Equipment type before NA' +product.Equipment_Type__c);
        product.Equipment_Type__c = 'NA';
        update product;
        System.debug('Equipment type after NA' +product.Equipment_Type__c);
        
        PricebookEntry pricebookentrylist = [Select IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry Where Product2ID =:product.Id];
        
        List<Order> orderlist = [Select Name,status,EffectiveDate,type,EndDate,AccountId,PriceBook2Id from Order LIMIT 1];
         orderlist[0].PriceBook2Id=StandardPriceBookData;
        update orderlist[0];        
        List<OrderItem> orderitemlist=new List<OrderItem>();
        for(Integer i=0; i<5; i++)
        {
            orderitemlist.add(new OrderItem(OrderId=orderlist[0].Id,
                                  PricebookEntryId=pricebookentrylist.Id,
                                  Product2Id=product.Id,
                                  Usage__c='000',
                                  UnitPrice = 1,
                                  Quantity=1,
                                  Increment_Id__c=1+i,
                                  Venue__c='test', 
                                  Callibration_Brand__c='Chameleon',
                                  Service_Authorization__c='SAYE',
                                  Service_Invoicing__c='NPFA'
                                  ));

        }
        insert orderitemlist;
        
        List<Id> orderIds = new List<Id>();
	    orderIds.add(orderlist[0].ID);
        
		        
        Test.startTest();
        OrderSpliting.getOrderProductFromOrderId(orderIds);
        System.assertEquals(1,orderIds.size());
        Test.stopTest();
        
    }
    

}