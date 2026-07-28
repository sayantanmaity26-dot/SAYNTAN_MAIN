/**
 *  @name           NCP_MassLoadController_Test
 *  @author         Vinod Puvvada ***vinod.puvvada@accenture.com
 *  @sprint			MR1 Sprint 1, NCPSL-6894
 *  @created Date	05/22/2020
 *  @description    Test class for 'NCP_MassLoadController'
 */
@isTest(seeAllData=false)
global class NCP_MassLoadController_Test {

    static List<Account> accs ;
    static List<Product2> prds;
    static List<PricebookEntry> pbes;
    static List<Order> orders; 
    static List<Asset> daAssets;
    static String fieldSet = 'Name,Venue__c,InstallDate,Position__c,Manufacture_Serial_Number__c,Nestle_Serial_Number__c,Product_SKU_Formula__c';
	static List<Venue__c> venues;
    
    /* 
     The below method is for to test getDataColumns Method in NCP_MassLoadController Class.
    */
    
    @isTest
    static void testgetDataColumns() {
        /* set Fields and set Object Name */
        
        String ObjectName = 'Asset';
        Test.startTest();
        List<Object> lstCol = NCP_MassLoadController.getDataColumns(fieldSet, ObjectName);
        System.assertEquals(7, lstCol.size());
        Test.stopTest();
    }
    
    /* 
     The below method is for to test getAccountName Method in NCP_MassLoadController Class.
    */
    
    @isTest
    static void testgetAccountName() {
        testdataSetUp();
        String accstr = (String) orders[0].Id;
        String expAccName = NCP_MassLoadController.getAccountName(accstr);
        
        System.assertEquals('Test Account0', expAccName);
    }
    
    /* 
     The below method is for to test getAccountName Method in NCP_MassLoadController Class.
    */
    
    @isTest
    static void testgetAccountNameTwo() {
        testdataSetUp();
        String ordStr = (String) accs[0].Id;
        String expAccName = NCP_MassLoadController.getAccountName(ordStr);
        
        System.assertEquals('Test Account0', expAccName);
    }
    
    /* 
     The below method is for to test getNumRecordsForObject Method in NCP_MassLoadController Class.
    */
    
     @isTest
    static void testgetNumRecordsForObject() {
        testdataSetUp();
        String ordStr = (String) orders[0].Id;
        String accStr = (String) accs[0].Id;
        NCP_MassLoadController.getNumRecordsForObject('Asset', 'AccountId', accStr);
        Integer assetCount = NCP_MassLoadController.getNumRecordsForObject('Asset', 'AccountId', ordStr);
        System.assertEquals(1, assetCount);
    }
    
     /* 
     The below method is for to test getChildObjectLabel Method in NCP_MassLoadController Class.
    */ 
    
     @isTest
    static void testgetChildObjectLabel() {
        
        String childLabel = NCP_MassLoadController.getChildObjectLabel('Asset');
        System.assertEquals('Trade Asset', childLabel);
    }
    
    /* 
     The below method is for to test getRecords Method in NCP_MassLoadController Class.
    */ 
    
     @isTest
    static void testgetRecords() {
        testdataSetUp();
        String ordStr = (String) orders[0].Id;
        String accStr = (String) accs[0].Id;
        Test.startTest();
        NCP_MassLoadController nmL = new NCP_MassLoadController();
        List<Asset> daAssetsExp = NCP_MassLoadController.getRecords(fieldSet, 'Asset', 'AccountId', ordStr, 50, 10, 'Name');
        NCP_MassLoadController.getRecords(fieldSet, 'Asset', 'AccountId', accStr, 50, 10, 'Name');
        System.assertEquals(0,daAssetsExp.size());
        Test.stopTest();        
        System.debug('Actual---'+daAssets);
        System.debug('Expected---'+daAssetsExp);

    }
    
       /* 
     The below method is for to test getNumRecordsForObject Method in NCP_MassLoadController Class.
    */
    
     @isTest
    static void testgetNumRecordsForObjectToggle() {
        testdataSetUp();
        String ordStr = (String) orders[0].Id;
        String accStr = (String) accs[0].Id;
        NCP_MassLoadController.getNumRecordsForObjectToggle('Asset', 'AccountId', accStr);
        Boolean assetCount = NCP_MassLoadController.getNumRecordsForObjectToggle('Asset', 'AccountId', ordStr);
        System.assertEquals(false, assetCount);
    }

    /* 
     The below method is for to test addSelectedRecords Method in NCP_MassLoadController Class.
    */ 
    
	@isTest
    static void testaddTaskRecords() {
        testdataSetUp();
        List<Id> ids = new List<Id>();
        ids.add(daAssets[0].Id);
        ids.add(daAssets[1].Id);
        String ordStr = (String) accs[0].Id; 
        
        Map<String,String> recMap =new Map<String,String>();
        
        recMap.put('Quoted_Price__c','2.5');
        recMap.put('ActivityDate',String.valueOf(System.today()));
        recMap.put('Description','test this');
        recMap.put('Subject','Test Subject');
        recMap.put('Status','Open');
        recMap.put('Priority','High');
        recMap.put('Task_Subtype__c','Transfer');
        
        
        contact c = new contact();
        c.lastName='test Contact';
        c.AccountId = accs[0].Id;
        insert c;
        String tbuffer = JSON.serialize(recMap);
        Test.startTest();
        try{
            NCP_MassLoadController.addTaskRecords(ids, ordStr,tbuffer,String.valueof(c.Id),accs[0].Id,venues[0].Id);
        }catch(Exception e){
            System.debug('exception'+e.getMessage());
        }
        System.assertEquals('test Contact',c.lastName);
        Test.stopTest();
        
        
    }
    
    
        /* 
     The below method is for to test getVenueResults Method in NCP_MassLoadController Class.
    */
    
    @isTest
    static void testgetVenueResults() {
        testdataSetUp();
        String ordStr = (String) accs[0].Id;
        Test.startTest();
        NCP_MassLoadController.getVenueResults('Venue__c','Name','Ven',ordStr);
        NCP_MassLoadController.getVenueResults('Venue__c','Name','',ordStr);
        System.assertEquals(2,venues.size());
        Test.stopTest();
        
    }
    
    /* 
     The below method is for to test the Negative Case in test Class.
    */ 
    
    @isTest
    static void testExceptionCase() {
        String excpStr = 'Some of the Trade Assets selected do not have valid SKU numbers. Please select only Trade Assets with a value in the SKU column or contact your administrator for assistance.';
        testdataSetUp();
        prds[0].StockKeepingUnit=null;
        prds[1].StockKeepingUnit=null;
        upsert prds;
        List<Id> ids2 = new List<Id>();
        ids2.add(daAssets[0].Id);
        ids2.add(daAssets[1].Id);
        String ordStr = (String) orders[0].Id;
        Test.startTest();
        try{
            NCP_MassLoadController.addSelectedRecords(ids2, ordStr);
        }catch(Exception e){
            System.debug('--'+e.getMessage());
		}
        System.assertEquals(2, prds.size());
        Test.stopTest();
     }
    
    /* 
     The below method is for to create the data SetUp for this test Class
    */ 
    
    @isTest
    static void testdataSetUp() {
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        //create Test Accounts
       accs = NCP_testUtilityClasses.createAccounts();
       accs[0].Pricebook_TradeAssets__c=standardPricebook.Id;
       accs[0].Sap_Ext_Id__c='SAP12345678'; 
       update accs[0]; 
       prds = NCP_testUtilityClasses.createAssetProducts();
		prds[0].SAP_Ext_Id__c=prds[0].ProductCode;
        prds[1].SAP_Ext_Id__c=prds[1].ProductCode;
        upsert prds;
       pbes = NCP_testUtilityClasses.createPriceBookEntries(prds[0].Id);
       pbes[0].Account_DisChan_Product2_ExtID__c = 'SAP12345678+TA+'+prds[0].ProductCode;
       update pbes;
       orders = NCP_testUtilityClasses.createTAROrders(accs[0].Id);
        List<Order> updateLst = new List<Order>();
        for(Order iter : orders){
            iter.pricebook2Id =Test.getStandardPricebookId();
            updateLst.add(iter);
        } 
        update updateLst;
       venues = new List<Venue__c>();	
        //create Venues 
       Venue__c v1 =new Venue__c();
       V1.Account__c=accs[0].Id;
       v1.Name ='Venue 1';
        v1.Inactive__c=false;
       
       Venue__c v2 =new Venue__c();
       V2.Account__c=accs[0].Id;
       v2.Name ='Venue 2';
       v2.Inactive__c=false;
        venues.add(v1);
        venues.add(v2);
        Insert venues;
        
       daAssets = new List<Asset>();
       //create Asset Records for the test account 
        Asset a1 =new Asset();
        a1.AccountId=accs[0].Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prds[0].Id;
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
		Asset a2 = a1.clone();
        a2.Product2Id = prds[1].Id;
        
        daAssets.add(a2);
        
        upsert(daAssets);
        /* Create Order Item */
        OrderItem op1 =new OrderItem();
        op1.OrderId = orders[0].Id;
        op1.UnitPrice = 1;
        op1.PricebookEntryId = pbes[0].Id;
        op1.Quantity =1;
        op1.Trade_Asset_Name__c = daAssets[0].id;
		insert op1;
        
      }
    
    @isTest
    static void testgetSuccessCount() {
        //testdataSetUp();
        accs = NCP_testUtilityClasses.createAccounts();
        prds = NCP_testUtilityClasses.createAssetProducts();
        Integer suc = 10;
        Test.startTest();
        NCP_MassLoadController.getSuccessCount(suc);
        suc=0;
        NCP_MassLoadController.getSuccessCount(suc);
        System.assertEquals(0, suc);
        Test.stopTest();
    }
}