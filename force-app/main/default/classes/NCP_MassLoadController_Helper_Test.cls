@isTest(seeAllData=false) 
public class NCP_MassLoadController_Helper_Test {
    
    @testSetup
    static void setup() {
        Account acc = new Account(name='Test Account',SAP_Ext_ID__c='001234568');
        insert acc;
        Account repacc = new Account(name='Rep Account',SAP_Ext_ID__c='001234868',NCP_Representative_Account__c =  true);
        insert repacc;
        
        Product2 prod1 = new Product2(Name='TestProduct',StockKeepingUnit='123',SAP_Ext_Id__c ='2345678' );
        insert prod1;
        
        Id pricebookId2 = Test.getStandardPricebookId();
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=acc.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1.Id;
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id = pricebookId2,Product2Id = prod1.Id,Account_DisChan_Product2_ExtID__c='001234568+TA+123',
                                                UnitPrice = 1020,IsActive = true);
        Insert pbe;
        
        Pricebook2 customPrice = new Pricebook2();
        customPrice.Account_DistributionChannel_ExtID__c ='001234868+TA';
       	customPrice.IsActive = true;
        customPrice.Name = 'custom pricebook';
        insert customPrice;
        
        Pricebookentry customPbe = new Pricebookentry();
        customPbe.Pricebook2Id = customPrice.Id;
        customPbe.Account_DisChan_Product2_ExtID__c = '001234868+TA+2345678';
        customPbe.Product2Id = prod1.Id;
        customPbe.UnitPrice = 10;
        insert customPbe;
        
        
        Map<String,PricebookEntry> pbeList = new Map<String,PricebookEntry>();
        pbeList.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        Id OrderRTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_DRAFT_TAR_ORDER').getRecordTypeId();
        Order ord = new Order(AccountId =acc.Id,RecordTypeId = OrderRTId, Pricebook2Id= customPrice.Id, Status = 'Draft',EffectiveDate = Date.today(),
                              Type = 'TA_Retrieval');
        insert ord;
        ord.Pricebook2Id = customPrice.Id;
        update ord;
        
        Order ordr = [SELECT Id,Pricebook2Id,AccountId FROM Order WHERE Id = :ord.Id ];
        system.debug('<<ordr>>'+ordr);
        
        system.assertEquals(customPrice.Id,ordr.PriceBook2Id,'The Order price book was modified after it was inserted');
        
        OrderItem op1 =new OrderItem();
        op1.OrderId = ord.Id;
        op1.UnitPrice = 1;
        op1.PricebookEntryId = customPbe.Id;
        op1.Quantity =1;
        op1.Trade_Asset_Name__c = daAssets[0].id;
        insert op1;
        
    }
    
    
    static testMethod Integer processSKUMethod()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,RecordTypeId,RecordType.DeveloperName,AccountId,Pricebook2Id,Pricebook2.Account_DistributionChannel_ExtID__c from Order where AccountId = :accId.Id];
        system.debug('==ord=='+ord);
        Product2 prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Product2.StockKeepingUnit,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        PricebookEntry pbe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Account_DisChan_Product2_ExtID__c = '001234868+TA+2345678' ];
        System.debug('pbe: '+pbe);
        Map<String,PricebookEntry> pbeList = new Map<String,PricebookEntry>();
        pbeList.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=accId.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1.Id;
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        insert daAssets;
        Asset a2 = [Select AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,
                    InstallDate,Product2Id,AccountId_Sap_Ext_Id__c,Name,Product_SKU_Formula__c,
                    Position__c,Venue__c from Asset];
        Map<Id,Asset> assList = new Map<Id,Asset>();
        assList.put(null, a2);
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                
                Test.startTest();
        Integer processSKU = NCP_MassLoadController_Helper.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(1, daAssets.Size());     
        Test.stopTest();
        
        
        return processSKU;
        
    }
    
    static testMethod Integer processSKUMethodSKUNull()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,AccountId,RecordType.DeveloperName,RecordTypeId,Pricebook2Id,Pricebook2.Account_DistributionChannel_ExtID__c from Order where AccountId = :accId.Id];
        Product2 prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Product2.StockKeepingUnit,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        PricebookEntry pbe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Account_DisChan_Product2_ExtID__c ='001234868+TA+2345678'];
        System.debug('pbe: '+pbe);
        Map<String,PricebookEntry> pbeList = new Map<String,PricebookEntry>();
        pbeList.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=accId.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1.Id;
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        insert daAssets;
        
        Map<Id,Asset> assList = new Map<Id,Asset>();
        assList.put(null, a1);
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                
                Test.startTest();
        Integer processSKU = NCP_MassLoadController_Helper.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(1, daAssets.Size());     
        Test.stopTest();
        
        return processSKU;
        
    }
    
    static testMethod Integer processSKUMethodAssetMapNull()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,AccountId,RecordType.DeveloperName,RecordTypeId,Pricebook2Id,Pricebook2.Account_DistributionChannel_ExtID__c from Order where AccountId = :accId.Id];
        Product2 prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Product2.StockKeepingUnit,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        PricebookEntry pbe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Account_DisChan_Product2_ExtID__c ='001234868+TA+2345678'];
        System.debug('pbe: '+pbe);
        Map<String,PricebookEntry> pbeList = new Map<String,PricebookEntry>();
        pbeList.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        
        Map<Id,Asset> assList = new Map<Id,Asset>();
        
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                
                Test.startTest();
        Integer processSKU = NCP_MassLoadController_Helper.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(0, accIds.Size());     
        Test.stopTest();
        
        return processSKU;
        
    }
    
}