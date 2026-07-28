@isTest 
public class NCP_Generic_Pricing_Logic_Test {
    
    @testSetup
    static void setup() {
        
        List<Product2> prod1 = new List<Product2>();
        prod1.add(new Product2(Name='TestProduct',SAP_Ext_Id__c='123',IsActive=true,Material_Type__c='ZGNV', Basket__c=false,StockKeepingUnit='123')) ;
        insert prod1;
        System.debug('prod1'+prod1);
        
        Id pricebookId = Test.getStandardPricebookId();
        PricebookEntry standardPrice = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = prod1[0].Id,UnitPrice = 10000, IsActive = true,
                                                          UseStandardPrice=false);
        insert standardPrice;
        System.debug('standardPrice'+standardPrice);
        
        Pricebook2 pb= new Pricebook2(Name='001234568'+'TA', isActive=true);
        insert pb;
        System.debug('pricebook'+pb);
        PricebookEntry pbe = new PricebookEntry(Pricebook2Id = pb.Id,Product2Id = prod1[0].Id,
                                                UnitPrice = 1020,IsActive = true,Account_DisChan_Product2_ExtID__c='001234568+TA+123');
        Insert pbe;
        System.debug('pricebookentry'+pbe);
        
        Account acc = new Account(name='Test Account',NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='001234568',
                                  Route_To_Market__c='Direct Only',Segment__c='0201',Pricebook_TradeAssets__c=pb.Id,Banner__c='B0001',
                                  FSM__c='FSM0045');
        insert acc;
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=acc.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1[0].Id;
        a1.AccountId_Sap_Ext_Id__c='0987';
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        
        Order ord = new Order(AccountId =acc.Id,Pricebook2Id= pb.Id, Status = 'Draft',EffectiveDate = Date.today(),
                              Type = 'TA_Retrieval');
        insert ord;
         ord.Pricebook2Id = pb.Id;
         update ord;
        
        OrderItem op1 =new OrderItem();
        op1.OrderId = ord.Id;
        op1.UnitPrice = 1;
        op1.PricebookEntryId = pbe.Id;
        op1.Quantity =1;
        op1.Trade_Asset_Name__c = daAssets[0].id;
        insert op1;
        
    }
    
    
    static testMethod Integer processSKUMethod()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,AccountId from Order where AccountId = :accId.Id];
        List<Product2> prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        List<PricebookEntry> pricebe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry];
        //System.debug('pricebe: '+pricebe);
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=accId.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1[0].Id;
        a1.AccountId_Sap_Ext_Id__c='0987';
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        insert daAssets;
        
        Asset a2 = [Select AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,
                    InstallDate,Product2Id,AccountId_Sap_Ext_Id__c,Name,Product_SKU_Formula__c,Position__c,Venue__c from Asset];
        System.debug('a2.Product_SKU_Formula__c: '+a2.Product_SKU_Formula__c);
        Map<Id,Asset> assList = new Map<Id,Asset>();
        assList.put(prod1[0].Id, a2);
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                System.debug('allAsset: '+allAsset);
        System.debug('assList: '+assList);
        System.debug('ord: '+ord);
        System.debug('nulAsset: '+nulAsset);
        
        Test.startTest();
        Integer processSKU = NCP_Generic_Pricing_Logic.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(1, prod1.Size());     
        Test.stopTest();
        
        return processSKU;
        
    }
    
    static testMethod Integer processSKUMethodSKUNull()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,AccountId from Order where AccountId = :accId.Id];
        List<Product2> prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        List<PricebookEntry> pricebe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry];
        //System.debug('pricebe: '+pricebe);
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=accId.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1[0].Id;
        a1.AccountId_Sap_Ext_Id__c='0987';
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        insert daAssets;
        
        
        Map<Id,Asset> assList = new Map<Id,Asset>();
        assList.put(prod1[0].Id, a1);
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                System.debug('allAsset: '+allAsset);
        System.debug('assList: '+assList);
        System.debug('ord: '+ord);
        System.debug('nulAsset: '+nulAsset);
        
        Test.startTest();
        Integer processSKU = NCP_Generic_Pricing_Logic.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(1, prod1.Size());     
        Test.stopTest();
        
        return processSKU;
        
    }
    
    
    static testMethod Integer processSKUMethodAssetMapNull()
    {
        Account accId = [Select Id,SAP_Ext_ID__c from Account where Name = 'Test Account'];
        Order ord = [Select id,Type,Order_Error_Log__c,AccountId from Order where AccountId = :accId.Id];
        List<Product2> prod1 = [Select Id,StockKeepingUnit from Product2 where Name = 'TestProduct'];
        List<PricebookEntry> pricebe = [Select Id,UnitPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry];
        //System.debug('pricebe: '+pricebe);
        List<Asset> as1= [Select Id,AccountId,Nestle_Serial_Number__c,Manufacture_Serial_Number__c,InstallDate,Product2Id,Product2.StockKeepingUnit,Name,
                          Position__c,Product_SKU_Formula__c from Asset where AccountId = :accId.Id];
        
        List<Account>accIds = new List<Account>();
        
        OrderItem oi1 = [Select Id,PricebookEntryId from OrderItem where OrderId = :ord.Id];
        
        List<Id> accList = new List<Id>(new Map<Id, Account>(accIds).keySet());
        
        List<Asset>daAssets = new List<Asset>();
        //create Asset Records for the test account
        Asset a1 =new Asset();
        a1.AccountId=accId.Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
        a1.Product2Id = prod1[0].Id;
        a1.AccountId_Sap_Ext_Id__c='0987';
        a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        
        
        Map<Id,Asset> assList = new Map<Id,Asset>();
        //assList.put(prod1[0].Id, a1);
        
        Set<String> nulAsset = new Set<String>{'001'};
            Set<String> allAsset = new Set<String>{'123'};
                System.debug('allAsset: '+allAsset);
        System.debug('assList: '+assList);
        System.debug('ord: '+ord);
        System.debug('nulAsset: '+nulAsset);
        
        Test.startTest();
        Integer processSKU = NCP_Generic_Pricing_Logic.processSKUsForOrderItem(allAsset,ord,assList,nulAsset);   
        System.assertEquals(1, prod1.Size());     
        Test.stopTest();     
        
        return processSKU;
        
    }
}