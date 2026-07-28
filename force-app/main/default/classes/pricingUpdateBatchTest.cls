@IsTest
public class pricingUpdateBatchTest {
    @IsTest static void oppTestBatch(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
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
        AccountObj.RecordTypeId = AccRTId;
        AccountObj.Pricing_Notes__c='Aramark SBC RG ONLY - BB';
        insert AccountObj;
        
        Opportunity opp = new Opportunity();
        opp.name = 'testOpportunity';
        opp.Pricebook2Id = standardPricebook.Id;
        opp.StageName = 'Lead';
        opp.CloseDate = system.today();
        opp.AccountId= AccountObj.Id;
        opp.Pricing_Status__c='Ready';
        insert opp;
        
        Product2 prod = new Product2(Name='Test Product', Description='Test Product 1', productCode='ABC',SAP_Ext_Id__c='12381798',isActive=true,Sales_UoM__c = 'INC');
        insert prod;
         
        PriceBookEntry standardPrice = new PriceBookEntry();
        standardPrice.Pricebook2Id = standardPricebook.Id;
        standardPrice.Product2Id = prod.Id;
        standardPrice.UnitPrice = 1;
        standardPrice.IsActive = true;
        standardPrice.UseStandardPrice = false;
    	insert  standardPrice;  
			         
        
        OpportunityLineItem oLI = new OpportunityLineItem();
        oLI.OpportunityId = opp.Id; 
        oLI.Active__c = true;
        oLI.Discount__c = 5;
        oLI.Product2Id =prod.Id;
        oLI.UnitPrice = 10;
        oLI.Quantity = 1;
        insert oLI;
        
        Quote quot = new Quote(); 
        quot.Name='Test Quote';
        quot.status='Draft';
        quot.OpportunityId=opp.Id;
        quot.PriceBook2Id=standardPricebook.Id;
		quot.Pricing_Status__c ='Ready';     
        insert quot;
        
        Order ord = new Order();
        ord.Name = 'Test Order';
        ord.status='Draft';
        ord.EffectiveDate=System.Today();
        ord.AccountId=AccountObj.Id;
        ord.PriceBook2Id = standardPricebook.Id;
        insert ord;
           
		PricingStaging__c priceStage = new PricingStaging__c();
        priceStage.Object_Id__c = opp.Id;
        priceStage.Active__c = true;
        priceStage.Unit_Price__c = 100;
        priceStage.Base_Price__c = 70;
        priceStage.Discount__c = 5;
        priceStage.Material_Number__c = '12381798';
        priceStage.Sell_Unit_Of_Measure__c = 'INC';
        insert priceStage;
        
        PricingStaging__c priceStageI = new PricingStaging__c();
        priceStageI.Object_Id__c = quot.Id;
        priceStageI.Active__c = true;
        priceStageI.Unit_Price__c = 100;
        priceStageI.Base_Price__c = 70;
        priceStageI.Discount__c = 5;
        priceStageI.Material_Number__c = '12381798';
        priceStageI.Sell_Unit_Of_Measure__c = 'INC';
        insert priceStageI;
        
        PricingStaging__c priceStageII = new PricingStaging__c();
        priceStageII.Object_Id__c = ord.Id;
        priceStageII.Active__c = true;
        priceStageII.Unit_Price__c = 100;
        priceStageII.Base_Price__c = 70;
        priceStageII.Discount__c = 5;
        priceStageII.Material_Number__c = '12381798';
        priceStageII.Sell_Unit_Of_Measure__c = 'INC';
        insert priceStageII;
        List<String> oppIdLst = new List<String>();
        List<String> qutIdLst = new List<String>();
        List<String> ordIdLst = new List<String>();
        oppIdLst.add(opp.Id);
        qutIdLst.add(quot.Id);
        ordIdLst.add(ord.Id);
        
        priceUpdateHandler.updatePrice(oppIdLst);
        priceUpdateHandler.updatePrice(qutIdLst);
        priceUpdateHandler.updatePrice(ordIdLst);
        //Id jobId = Database.executeBatch(new snowflakePricingUpdateBatch(oppIdLst));
    }
    @IsTest static void quoteTestBatch(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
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
        AccountObj.RecordTypeId = AccRTId;
        AccountObj.Pricing_Notes__c='Aramark SBC RG ONLY - BB';
        insert AccountObj;
        
        Opportunity opp = new Opportunity();
        opp.name = 'testQuote';
        opp.Pricebook2Id = standardPricebook.Id;
        opp.StageName = 'Lead';
        opp.CloseDate = system.today();
        opp.AccountId= AccountObj.Id;
        opp.Pricing_Status__c='Ready';
        insert opp;
        
        Product2 prod = new Product2(Name='Test Product', Description='Test Product 1', productCode='ABC',SAP_Ext_Id__c='12381798',isActive=true,Sales_UoM__c='IEM');
        insert prod;
         
        PriceBookEntry standardPrice = new PriceBookEntry();
        standardPrice.Pricebook2Id = standardPricebook.Id;
        standardPrice.Product2Id = prod.Id;
        standardPrice.UnitPrice = 1;
        standardPrice.IsActive = true;
        standardPrice.UseStandardPrice = false;
    	insert  standardPrice;  
			         
        
        OpportunityLineItem oLI = new OpportunityLineItem();
        oLI.OpportunityId = opp.Id; 
        oLI.Active__c = true;
        oLI.Discount__c = 5;
        oLI.Product2Id =prod.Id;
        oLI.UnitPrice = 10;
        oLI.Quantity = 1;
        insert oLI;
        
        Quote quot = new Quote(); 
        quot.Name='Test Quote';
        quot.status='Draft';
        quot.OpportunityId=opp.Id;
        quot.PriceBook2Id=standardPricebook.Id;
		quot.Pricing_Status__c ='Ready';     
        insert quot; 
        quot.PriceBook2Id=standardPricebook.Id;
        update quot;
        
        QuoteLineItem qLI = new QuoteLineItem();
        qLI.pricebookentryId = standardPrice.Id;
        qLI.quoteId = quot.Id; 
        qLI.Active__c = true;
        qLI.Discount__c = 5;
        qLI.Product2Id =prod.Id;
        qLI.UnitPrice = 10;
        qLI.Quantity = 1;
        insert qLI;
        
       	PricingStaging__c priceStageI = new PricingStaging__c();
        priceStageI.Object_Id__c = quot.Id;
        priceStageI.Active__c = true;
        priceStageI.Unit_Price__c = 100;
        priceStageI.Base_Price__c = 70;
        priceStageI.Discount__c = 5;
        priceStageI.Material_Type__c = 'FG';
        priceStageI.Material_Number__c = '12381798';
        priceStageI.Sell_Unit_Of_Measure__c = 'IEM';
        insert priceStageI;
        
       
       // List<String> oppIdLst = new List<String>();
        List<String> qutIdLst = new List<String>();
       // List<String> ordIdLst = new List<String>();
       // oppIdLst.add(opp.Id);
        qutIdLst.add(quot.Id);
       // ordIdLst.add(ord.Id);
        
       // priceUpdateHandler.updateOppPrice(oppIdLst);
        priceUpdateHandler.updatePrice(qutIdLst);
      //  priceUpdateHandler.updateOppPrice(ordIdLst);
        //Id jobId = Database.executeBatch(new snowflakePricingUpdateBatch(oppIdLst));
    }
    @IsTest static void orderTestBatch(){
        
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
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
        AccountObj.RecordTypeId = AccRTId;
        AccountObj.Pricing_Notes__c='Aramark SBC RG ONLY - BB';
        insert AccountObj;
        
        Opportunity opp = new Opportunity();
        opp.name = 'testQuote';
        opp.Pricebook2Id = standardPricebook.Id;
        opp.StageName = 'Lead';
        opp.CloseDate = system.today();
        opp.AccountId= AccountObj.Id;
        opp.Pricing_Status__c='Ready';
        insert opp;
        
        Product2 prod = new Product2(Name='Test Product', Description='Test Product 1', productCode='ABC',SAP_Ext_Id__c='12381798',isActive=true,Sales_UoM__c ='ANZ');
        insert prod;
         
        PriceBookEntry standardPrice = new PriceBookEntry();
        standardPrice.Pricebook2Id = standardPricebook.Id;
        standardPrice.Product2Id = prod.Id;
        standardPrice.UnitPrice = 1;
        standardPrice.IsActive = true;
        standardPrice.UseStandardPrice = false;
    	insert  standardPrice;  
			         
        
        OpportunityLineItem oLI = new OpportunityLineItem();
        oLI.OpportunityId = opp.Id; 
        oLI.Active__c = true;
        oLI.Discount__c = 5;
        oLI.Product2Id =prod.Id;
        oLI.UnitPrice = 10;
        oLI.Quantity = 1;
        insert oLI;
        
        Quote quot = new Quote(); 
        quot.Name='Test Quote';
        quot.status='Draft';
        quot.OpportunityId=opp.Id;
        quot.PriceBook2Id=standardPricebook.Id;
		quot.Pricing_Status__c ='Ready';     
        insert quot;  
        
        Order ord = new Order();
        ord.Name = 'Test Order';
        ord.status='Draft';
        ord.EffectiveDate=System.Today();
        ord.AccountId=AccountObj.Id;
        ord.PriceBook2Id = standardPricebook.Id;
        insert ord;
        ord.PriceBook2Id = standardPricebook.Id;
        update ord;
        
        OrderItem ordItem = new OrderItem();
        ordItem.pricebookentryId = standardPrice.Id;
        ordItem.orderId = ord.Id; 
        ordItem.Active__c = true;
        ordItem.Discount__c = 5;
        ordItem.Product2Id =prod.Id;
        ordItem.UnitPrice = 10;
        ordItem.Quantity = 1;
        insert ordItem;
           
		PricingStaging__c priceStageII = new PricingStaging__c();
        priceStageII.Object_Id__c = ord.Id;
        priceStageII.Active__c = true;
        priceStageII.Unit_Price__c = 100;
        priceStageII.Base_Price__c = 70;
        priceStageII.Discount__c = 5;
        priceStageII.Material_Type__c = 'FG';
        priceStageII.Material_Number__c = '12381798';
        priceStageII.Sell_Unit_Of_Measure__c = 'ANZ';
        insert priceStageII;
        
       
       // List<String> oppIdLst = new List<String>();
       // List<String> qutIdLst = new List<String>();
        List<String> ordIdLst = new List<String>();
       // oppIdLst.add(opp.Id);
        //qutIdLst.add(quot.Id);
        ordIdLst.add(ord.Id);
        
       // priceUpdateHandler.updateOppPrice(oppIdLst);
       // priceUpdateHandler.updatePrice(qutIdLst);
        priceUpdateHandler.updatePrice(ordIdLst);
        //Id jobId = Database.executeBatch(new snowflakePricingUpdateBatch(oppIdLst));
    }
}