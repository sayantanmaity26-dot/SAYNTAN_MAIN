/** Test class for 'OrderController'
*  @name       OrderControllerTest
*  @author     Cognizant
*  @version    V1.0
	Sprint      : 5.5 Minor. 
 * Jira Ticket : NCPSL-18831.
*/
@IsTest(seeAllData=false)
private class OrderControllerTest {
    
    /** Sets up test data for class
    *  @name   setupdata
   */
    @testSetup
    static void setup(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id StandardPriceBookData = Test.getStandardPricebookId();
        
        Account AccountObj=new Account();
        AccountObj.Name='Test one';
        AccountObj.Account_Type__c='SAP Account';
        AccountObj.DBA_Name__c='Tester'; 
        AccountObj.Price_Group__c='UJ';
        AccountObj.Segment__c='0611';
        AccountObj.IndustryCode__c='061113';
        AccountObj.Route_To_Market__c='Unknown';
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
        orderobj.add(new Order(Name='Test Order', status='Submitted',EffectiveDate=System.Today()-1, type = 'TA_Placement',
                             AccountId=AccountObj.Id , PriceBook2Id= StandardPriceBookData
                            ));
        
        insert orderobj;
        orderobj[0].PriceBook2Id= StandardPriceBookData;
        update orderobj;
        Product2 product = [Select Name,Productcode,IsActive,SAP_Ext_Id__c,Equipment_Type__c,Material_Type__c from Product2 Where Name ='Test877898991'];
        
        PricebookEntry pricebookentrylist = [Select IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice from PricebookEntry where Product2ID=:product.Id];
        
        List<OrderItem> orderitemlist=new List<OrderItem>();
        for(Integer i=0; i<5; i++)
        {
            orderitemlist.add(new OrderItem(OrderId=orderobj[0].Id,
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
    }
    
    /** isTest  for class
*  @name   isTest
*/
    @isTest
    static void getOrdersTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Order> r =OrderController.getOrders();
            System.assertEquals(1,r.size());
            Date Fromdate =System.Today()-1;
            Date Todate =System.Today()+6;
            List<String> Status = new List<String>();
            status.add('Submitted');
            List<Order> Obj = orderController.getorderfilter(Fromdate,Todate,Status);
            System.assertEquals(1,obj.size());
            List<Order> idslist = [select id from order];
            List<String> ids = new List<String>();
            for(order variable : idslist){
                String s = (String)variable.id;
                ids.add(s);
            }
            orderController.CallingBatchclass(ids);
            System.assertEquals(1,[select count() from order]);
           
            Test.stopTest();
           
        } 
        
    }
  
    
}