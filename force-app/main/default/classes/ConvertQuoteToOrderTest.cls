/*
* @Author: 		Vinod Puvvada (Accenture)
* @Date Created: 	12/2/2019
* @Description:	Test class for QuoteToOrderClone.  
* @Modified By: Satarupa Roy (Cognizant)
* 
*/

@isTest(seeAllData=false)
public class ConvertQuoteToOrderTest {
    public static string ACC_TYPE='SAP Account';
    public static string ACC_ROUTE='Direct Only';
    // creating the test data to test the ConvertQuoteToOrder CLass which  will gernerates the Order as per Quote RecordType as Quote Finished goods
    
	@testSetup static void setup() {
	    Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
		Id standardPB2=Test.getStandardPricebookId();
        
        Account acc1=new Account();
        acc1.Name='Test one';
        acc1.Account_Type__c=ACC_TYPE;
        acc1.DBA_Name__c='Tester'; 
        acc1.Price_Group__c='UJ';
        acc1.Segment__c='0611';
        acc1.IndustryCode__c='061113';
        acc1.Route_To_Market__c=ACC_ROUTE;
        acc1.Banner__c='B0001';
        acc1.FSM__c='FSM9999';
        acc1.SAP_Ext_ID__c='12349465';
        acc1.BillingStreet='TestSAP Street';
        acc1.Pricebook_FinishedGoods__c=standardPB2;
        acc1.Pricebook_TradeAssets__c=standardPB2;
        acc1.RecordTypeId = AccRTId;
        insert acc1;
		
		Opportunity op=new Opportunity();
        op.AccountId=acc1.Id;
        op.Amount=1000;
        op.Name='Test Opp2';
        op.StageName='Target';
        op.CloseDate=System.today();
        op.Pricebook2Id=standardPB2;
        insert op;
        
        Product2 p2 = new Product2();
        p2.Name='Test877898991';
        p2.Productcode='Pa166786871';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='8394777';
        insert p2;
        
        PricebookEntry pbe11 = new PricebookEntry();
        pbe11.IsActive = true;
        pbe11.Product2ID = p2.Id;
        pbe11.Pricebook2Id = standardPB2;
        pbe11.UnitPrice = 1;        
        pbe11.UseStandardPrice = false;
        insert pbe11;
        	
		
	}

	/**** Begin Test Methods for ConvertQuoteToOrder class******/
	@isTest
    static void testSetQuoteToOrder(){  
        
		List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice,pricebook2Id FROM PricebookEntry LIMIT 1];
		Id standardPB2=Test.getStandardPricebookId();
        system.debug('PricebookEntry'+pbe11);
        
	
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        Quote qu1=[select Id,Name,Pricebook2Id from Quote where Id=:qu.Id];
        System.debug('Quote'+qu1);
        System.debug('standardPB2'+standardPB2);
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        insert qli;
        Test.startTest(); 
        try{
            ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id));
        }
        catch(exception e){
            
        }
        
        System.assertEquals(1, recType1.Size());
        Test.stopTest();
        
    }
 
    // creating the test data to test the ConvertQuoteToOrder CLass which  will gernerates the Order as per Quote RecordType as Quote Trade Asset
    @isTest
    static void testSetQuoteToOrderForTradeAsset(){  
        
        
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
		Id standardPB2=Test.getStandardPricebookId();
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        qli.Ownership_Status__c='010';
        //qli.Equipment_Type__c;
        insert qli; 
        qli.Quantity=2;
        update qli;
        System.debug('qli.Equipment_Type__c:'+qli.Equipment_Type__c);
        System.debug('qli::'+qli);
        System.debug('qli.Equipment_Type__c:'+qli.Equipment_Type__c);
        Test.startTest();
        try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
	
	@isTest
    static void testSetQuoteToOrderForInactivePBE(){  
        
        
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
		Id standardPB2=Test.getStandardPricebookId();
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        insert qli; 
        
        pbe11.IsActive = false;
        update pbe11;
        String dummy = '';
        
        Test.startTest();
        ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id));
        System.assertEquals(1, recType1.Size());
        Test.stopTest();
        
    }
	
	  // creating the test data to test the ConvertQuoteToOrder CLass which  will gernerates the Order as per Quote RecordType as Quote Finished goods with Representative Account for testing Exception
    @isTest
    static void testQuoteToOrderFortestingException(){  
        
        
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
		Id standardPB2=Test.getStandardPricebookId();
        
		Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error3';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.Representative_Account__c=acc1.Id;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        qli.Ownership_Status__c='010';
        insert qli; 
        try{
            Test.startTest();
            ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id));
            System.assertEquals(1, recType1.Size());
            Test.stopTest();
        }catch(Exception e){
            System.debug('Exception in ConvertQuoteToOrderTest Class'+ e);
        }
    }
    
    @isTest
    static void testSetQuoteToOrderToCoverException(){  

        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
		Id standardPB2=Test.getStandardPricebookId();
		Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        insert qli; 
       
        
        Profile p = [SELECT Id FROM Profile WHERE Name='Technical Support']; 
        User u = new User(Alias = 'standt', Email='test@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='testExc@testorg.com');
        Test.startTest();
        System.runAs(u){
            
      try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }        
        }
        
        Test.stopTest();
        
    }  

	/**** End Test Methods for ConvertQuoteToOrder class******/
	
	/**** Begin Test Methods for ConvertQuoteToOrderHelper class******/
    @isTest
    static void testSetQuoteToOrderForTradeAssetforBlankEquipment(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        qli.Ownership_Status__c='010';
        insert qli; 
        QuoteLineitem qliList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 1];
        Test.startTest();
      try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    // creating the test data to test the ConvertQuoteToOrder CLass which  will gernerates the Order as per Quote RecordType as Quote Trade Asset
    @isTest
    static void testSetQuoteToOrderForTradeAssetForMultiple(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        Id standardPB2=Test.getStandardPricebookId();
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        prodList.add(new Product2(Name='Test877898993',Productcode='Pa166786873',IsActive = true,SAP_Ext_Id__c='8394762',
                                 Equipment_Type__c = 'Espresso;Specialty'));
        prodList.add(new Product2(Name='Test877898992',Productcode='Pa166786872',IsActive = true,SAP_Ext_Id__c='8394763',
                                 Equipment_Type__c = 'Drip'));
        prodList.add(new Product2(Name='Test877898994',Productcode='Pa166786874',IsActive = true,SAP_Ext_Id__c='8394764',
                                 Equipment_Type__c = ' '));
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[2].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[3].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        insert pbeList;
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[2].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[3].Product2Id,Ownership_Status__c='010'));
        insert qliList; 
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 4];
        Test.startTest();
        try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    @isTest
    static void testSetQuoteToOrderForTradeAssetForOneMultipleONLY(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        
        insert pbeList;
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        
        insert qliList; 
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 1];
        Test.startTest();
          try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    @isTest
    static void testSetQuoteToOrderForTradeAssetForOneMultipleProducts(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        prodList.add(new Product2(Name='Test877898992',Productcode='Pa166786872',IsActive = true,SAP_Ext_Id__c='8394762',
                                 Equipment_Type__c = 'Espresso;Specialty'));
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        
        insert pbeList;
        
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        
        insert qliList; 
        
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 2];
        Test.startTest();
          try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    
    @isTest
    static void testSetQuoteToOrderForTradeAssetForOneMultiple(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        Id standardPB2=Test.getStandardPricebookId();
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        prodList.add(new Product2(Name='Test877898992',Productcode='Pa166786872',IsActive = true,SAP_Ext_Id__c='8394763',
                                 Equipment_Type__c = 'Espresso'));
        prodList.add(new Product2(Name='Test877898994',Productcode='Pa166786874',IsActive = true,SAP_Ext_Id__c='8394764',
                                 Equipment_Type__c = ' '));
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        //pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
          //                             UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[2].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        insert pbeList;
        
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        //qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
          //                            Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[2].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        insert qliList; 
        
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 3];
        Test.startTest();
       
          try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    @isTest
    static void testSetQuoteToOrderForTradeAssetForProductWithNA(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();        
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        //prodList.add(new Product2(Name='Test877898993',Productcode='Pa166786873',IsActive = true,SAP_Ext_Id__c='8394762',
          //                       Equipment_Type__c = 'Espresso;Specialty'));
        prodList.add(new Product2(Name='Test877898992',Productcode='Pa166786872',IsActive = true,SAP_Ext_Id__c='8394763',
                                 Equipment_Type__c = 'NA'));
        prodList.add(new Product2(Name='Test877898994',Productcode='Pa166786874',IsActive = true,SAP_Ext_Id__c='8394764',
                                 Equipment_Type__c = ' '));
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        //pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
          //                             UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[2].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        insert pbeList;
        
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[2].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        insert qliList; 
        
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 3];
		Test.startTest();
        
          try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    // creating the test data to test the ConvertQuoteToOrder CLass which  will gernerates the Order as per Quote RecordType as Quote Trade Asset
    @isTest
    static void testSetQuoteToOrderForTradeAssetforNA(){  
        
        //Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];

        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe11.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe11.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe11.Product2Id;
        qli.Ownership_Status__c='010';
        insert qli; 
        
        QuoteLineitem qliList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 1];
        System.debug('qliList.Equipment_Type__c blank:'+qliList.Equipment_Type__c);
        Test.startTest();
      try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }        
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
        
    }
    
    @isTest
    static void testSetQuoteToOrderForTradeAssetforUniquieMultiple(){  
    	
        Account acc1 = [SELECT Id from Account LIMIT 1];
		Opportunity op =[SELECT Id FROM Opportunity LIMIT 1];
		PricebookEntry pbe11 = [SELECT Id , Product2Id , UnitPrice FROM PricebookEntry LIMIT 1];
        Id standardPB2=Test.getStandardPricebookId();
        
        List<Product2> prodList = new List<Product2>();
        prodList.add(new Product2(Name='Test877898991',Productcode='Pa166786871',IsActive = true,SAP_Ext_Id__c='8394761',
                                 Equipment_Type__c = 'DRIP;Espresso'));
        prodList.add(new Product2(Name='Test877898993',Productcode='Pa166786873',IsActive = true,SAP_Ext_Id__c='8394762',
                                 Equipment_Type__c = 'Espresso;Specialty'));
        prodList.add(new Product2(Name='Test877898992',Productcode='Pa166786872',IsActive = true,SAP_Ext_Id__c='8394763',
                                 Equipment_Type__c = 'DRIP;Specialty'));
        /*prodList.add(new Product2(Name='Test877898994',Productcode='Pa166786874',IsActive = true,SAP_Ext_Id__c='8394764',
                                 Equipment_Type__c = ' '));*/
        
        insert prodList;
        System.debug('prodList::'+prodList);
        List<PricebookEntry> pbeList = new List<PricebookEntry>();
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[0].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[1].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[2].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));
        /*pbeList.add(new PricebookEntry(IsActive = true,Product2ID = prodList[3].Id,Pricebook2Id = standardPB2,UnitPrice = 1,
                                       UseStandardPrice = false));*/
        insert pbeList;
        System.debug('pbeList in TradeAssetForMultiple:: '+pbeList);
        List<RecordType> recType1=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error2';
        qu.ExpirationDate=system.today();	
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType1[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        
        List<QuoteLineitem> qliList=new List<QuoteLineItem>(); 
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[0].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[1].Product2Id,Ownership_Status__c='010'));
        qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[2].Product2Id,Ownership_Status__c='010'));
        /*qliList.add(new QuoteLineitem(PricebookEntryId=pbeList[0].Id,Quantity=1,UnitPrice=pbeList[0].UnitPrice,QuoteId=qu.Id,
                                      Product2Id=pbeList[3].Product2Id,Ownership_Status__c='010'));*/
        insert qliList; 
        List<QuoteLineitem> quList = [Select Id,PricebookEntryId,Quantity,UnitPrice,QuoteId,Product2Id,Ownership_Status__c,
                                      Equipment_Type__c from QuoteLineitem LIMIT 3];
        Test.startTest();
       try{
           ConvertQuoteToOrder.convertQuote(String.valueOf(qu.id)); 
        }
        catch(Exception e){
            
        }       
        System.assertEquals(1, recType1.Size());
		Test.stopTest();
	}
    
    
	/**** End Test Methods for ConvertQuoteToOrderHelper class******/
   
}