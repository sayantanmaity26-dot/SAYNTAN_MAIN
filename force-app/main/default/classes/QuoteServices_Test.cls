/*
 @Author:-Khaleelur Rahman
 @Date Created :- 9th March,2020
 @Description :- Test Class to cover QuoteServices, Test Class to cover Baskets Method 'addChildsToBasketOrder' in order Services Class
*/
@isTest(seeAllData=false)
public class QuoteServices_Test {
      Public static string ACC_TYPE='SAP Account';
      Public static string ACC_NAME='FS USD USA List Price';
      Public static string ACC_PG='UJ';
      Public static string ACC_SEG='0611';
      Public static string ACC_IC='061113';
      Public static string ACC_ROUTE='Unknown';
       Public static string ACC_BANNER='B0001';
       Public static string ACC_FSM='FSM9999';
      Public static string OPP_NAME='Test Opp';

       @testSetup static void quoteDatasetup(){
		Id standardPB2=Test.getStandardPricebookId();
        Pricebook2 standardPricebook2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Account a = new Account(Name='Test Account',  DBA_Name__c='Tester',
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    Route_To_Market__c='Unknown',
                                    Banner__c='B0001',SAP_Ext_ID__c='1234',BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account',RecordTypeId = AccRTId);
            insert a;
        a.SAP_Ext_ID__c='45091842';
        a.Pricebook_FinishedGoods__c=standardPB2;
        update a;

        List<Opportunity> op=NCP_testUtilityClasses.createOpportunities(a.Id,a.Pricebook_FinishedGoods__c);

        List<Quote> quo= NCP_testUtilityClasses.createQuotes(op[0].id,a.id);
        List<Quote> qudel= NCP_testUtilityClasses.createQuotes(op[0].id,a.id);

    }

       @isTest
     static void TestQuoteLineItemsWithBasket(){
         Id stdPricebookId=Test.getStandardPricebookId();
        List<String> quoteIds=new List<string>();
         List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();

        List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);

        List<String> oppIds = new List<String>();
        Set<String> skus = new Set<String>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
        Map<String, PriceBookEntry> pbes=new Map<String, PriceBookEntry>();
         List<Opportunity> oppIdsList = new List<Opportunity>();

        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c=ACC_TYPE;
        acc.Name=ACC_NAME;
        acc.DBA_Name__c='Tester';
        acc.Price_Group__c=ACC_PG;
        acc.Segment__c=ACC_SEG;
        acc.IndustryCode__c=ACC_IC;
        acc.Route_To_Market__c=ACC_ROUTE;
        acc.Banner__c=ACC_BANNER;
        acc.FSM__c=ACC_FSM;
        acc.SAP_Ext_ID__c='1234975465';
        acc.BillingStreet='TestSAP Street1';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;

        Account acc2=new Account();
        acc2.Account_Type__c=ACC_TYPE;
        acc2.Name=ACC_NAME;
        acc2.DBA_Name__c='TesterDBA';
        acc2.Price_Group__c=ACC_PG;
        acc2.Segment__c=ACC_SEG;
        acc2.IndustryCode__c=ACC_IC;
        acc2.Route_To_Market__c=ACC_ROUTE;
        acc2.Banner__c=ACC_BANNER;
        acc2.FSM__c=ACC_FSM;
        acc2.SAP_Ext_ID__c='12349754659';
        acc2.BillingStreet='TestSAP Street2';
        acc2.Pricebook_FinishedGoods__c=standardPB;
        acc2.Pricebook_TradeAssets__c=standardPB;
        insert acc2;


        Opportunity o=new Opportunity();
        o.AccountId=acc.Id;
        o.Amount=1000;
        o.Name=OPP_NAME;
        o.StageName='Target';
        o.CloseDate=System.today();
        insert o;
        oppIds.add(o.Id);
        oppIdsList.add(o);
        system.debug('opp'+o.Id);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }

        Product2 p1 = new Product2();
        p1.Name='Basket8789pa';
        p1.Productcode='POkaty16786';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='83945';
        p1.Material_Type__c='Basket';
        insert p1;

        Product2 p2 = new Product2();
        p2.Name='Basket8789pia';
        p2.Productcode='POkaty16786';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='83946';
        p2.Material_Type__c='Basket';
        insert p2;
        skus.add(p1.SAP_Ext_Id__c);
        skus.add(p2.SAP_Ext_Id__c);

        List<PricebookEntry> pbe=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p1.Id];
        List<PricebookEntry> pbs=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p2.Id];

        List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        Test.startTest();
        Quote q=new Quote();
        q.Name='Test';
        q.OpportunityId=o.Id;
        q.Pricebook2Id=standardPB;
        q.RecordTypeId=recType1[0].Id;
        insert q;
         q.Pricebook2Id=standardPB;
         update q;
        
        quoteIds.add(q.Id);

        Quote qt=new Quote();
        qt.Name='Test2';
        qt.OpportunityId=o.Id;
        q.Representative_Account__c=acc2.Id;
        qt.Pricebook2Id=standardPB;
        qt.RecordTypeId=recType1[0].Id;
        insert qt;
        qt.Pricebook2Id=standardPB;
         update qt;
        quoteIds.add(qt.Id);

        QuoteLineitem q1=new QuoteLineItem();
        q1.PricebookEntryId=pes[0].Id;
        q1.Quantity=1;
        q1.UnitPrice=pes[0].UnitPrice;
        q1.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q1.Comped__c=false;
        

        QuoteLineitem q2=new QuoteLineItem();
        q2.PricebookEntryId=pes[0].Id;
        q2.Quantity=1;
        q2.UnitPrice=pes[0].UnitPrice;
        q2.QuoteId=q.Id;
        q2.Product2Id=p2s[0].Id;
        q2.Comped__c=false;
        

        QuoteLineitem q3=new QuoteLineItem();
        q3.PricebookEntryId=pes[0].Id;
        q3.Quantity=1;
        q3.UnitPrice=pes[0].UnitPrice;
        q3.QuoteId=qt.Id;
        q3.Product2Id=p2s[0].Id;
        q3.Comped__c=false;
        

        QuoteLineitem q4=new QuoteLineItem();
        q4.PricebookEntryId=pes[0].Id;
        q4.Quantity=1;
        q4.UnitPrice=pes[0].UnitPrice;
        q4.QuoteId=qt.Id;
        q4.Product2Id=p2s[0].Id;
        q4.Comped__c=false;
        
        qliList.add(q1);
        qliList.add(q2);
        qliList.add(q3);
        qliList.add(q4);
        pes[0].Account_DisChan_Product2_ExtID__c='1234975465+TA+83945';
        update pes;
         insert qliList;
        Test.stopTest();
    }

      @isTest
     static void TestQuoteLineItemsWithBasketWithRepAccount(){
         Id stdPricebookId=Test.getStandardPricebookId();
        List<String> quoteIds=new List<string>();
         List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();

        List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);

        List<String> oppIds = new List<String>();
        Set<String> skus = new Set<String>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
        Map<String, PriceBookEntry> pbes=new Map<String, PriceBookEntry>();
         List<Opportunity> oppIdsList = new List<Opportunity>();

        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c=ACC_TYPE;
        acc.Name=ACC_NAME;
        acc.DBA_Name__c='Tester1';
        acc.Price_Group__c=ACC_PG;
        acc.Segment__c=ACC_SEG;
        acc.IndustryCode__c=ACC_IC;
        acc.Route_To_Market__c=ACC_ROUTE;
        acc.Banner__c=ACC_BANNER;
        acc.FSM__c=ACC_FSM;
        acc.SAP_Ext_ID__c='1234975465';
        acc.BillingStreet='TestSAP Street3';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;

        Account acc2=new Account();
        acc2.Account_Type__c=ACC_TYPE;
        acc2.Name=ACC_NAME;
        acc2.DBA_Name__c='Tester2';
        acc2.Price_Group__c=ACC_PG;
        acc2.Segment__c=ACC_SEG;
        acc2.IndustryCode__c=ACC_IC;
        acc2.Route_To_Market__c=ACC_ROUTE;
        acc2.Banner__c=ACC_BANNER;
        acc2.FSM__c=ACC_FSM;
        acc2.SAP_Ext_ID__c='12349754659';
        acc2.BillingStreet='TestSAP Street4';
        acc2.Pricebook_FinishedGoods__c=standardPB;
        acc2.Pricebook_TradeAssets__c=standardPB;
        insert acc2;


        Opportunity o=new Opportunity();
        o.AccountId=acc.Id;
        o.Amount=1000;
        o.Name=OPP_NAME;
        o.StageName='Target';
        o.CloseDate=System.today();
        insert o;
        oppIds.add(o.Id);
        oppIdsList.add(o);
        system.debug('opp'+o.Id);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }

        Product2 p1 = new Product2();
        p1.Name='Basket8789pa';
        p1.Productcode='POkaty16786';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='83945';
        p1.Material_Type__c='Basket';
        insert p1;

        Product2 p2 = new Product2();
        p2.Name='Basket8789pia';
        p2.Productcode='POkaty16786';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='83946';
        p2.Material_Type__c='Basket';
        insert p2;
        skus.add(p1.SAP_Ext_Id__c);
        skus.add(p2.SAP_Ext_Id__c);

        List<PricebookEntry> pbe=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p1.Id];
        List<PricebookEntry> pbs=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p2.Id];

        List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        Quote q=new Quote();
        q.Name='Test';
        q.OpportunityId=o.Id;
        q.Representative_Account__c=acc2.Id;
        q.Pricebook2Id=standardPB;
        q.RecordTypeId=recType1[0].Id;
         test.starttest();
        insert q;
        
        quoteIds.add(q.Id);



        QuoteLineitem q1=new QuoteLineItem();
        q1.PricebookEntryId=pes[0].Id;
        q1.Quantity=1;
        q1.UnitPrice=pes[0].UnitPrice;
        q1.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q1.Comped__c=false;


        QuoteLineitem q2=new QuoteLineItem();
        q2.PricebookEntryId=pes[0].Id;
        q2.Quantity=1;
        q2.UnitPrice=pes[0].UnitPrice;
        q2.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q2.Comped__c=false;


        QuoteLineitem q3=new QuoteLineItem();
        q3.PricebookEntryId=pes[0].Id;
        q3.Quantity=1;
        q3.UnitPrice=pes[0].UnitPrice;
        q3.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q3.Comped__c=false;


        QuoteLineitem q4=new QuoteLineItem();
        q4.PricebookEntryId=pes[0].Id;
        q4.Quantity=1;
        q4.UnitPrice=pes[0].UnitPrice;
        q4.QuoteId=q.Id;
        q4.Product2Id=p2s[0].Id;
        q4.Comped__c=false;

        qliList.add(q1);
        qliList.add(q2);
        qliList.add(q3);
        qliList.add(q4);
        pes[0].Account_DisChan_Product2_ExtID__c='12349754659+TA+83945';
         
        update pes;
         insert qliList;
test.stoptest();
    }
    
    
    
      @isTest
       static void qItemBasOwnRepAcct(){
        List<String> quoteIds=new List<string>();
         List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();

        List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);

        List<String> oppIds = new List<String>();
        Set<String> skus = new Set<String>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
       
         List<Opportunity> oppIdsList = new List<Opportunity>();

        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c=ACC_TYPE;
        acc.Name=ACC_NAME;
        acc.DBA_Name__c='Tester1';
        acc.Price_Group__c=ACC_PG;
        acc.Segment__c=ACC_SEG;
        acc.IndustryCode__c=ACC_IC;
        acc.Route_To_Market__c=ACC_ROUTE;
        acc.Banner__c=ACC_BANNER;
        acc.FSM__c=ACC_FSM;
        acc.SAP_Ext_ID__c='1234975465';
        acc.BillingStreet='TestSAP Street3';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;

        Account acc2=new Account();
        acc2.Account_Type__c=ACC_TYPE;
        acc2.Name=ACC_NAME;
        acc2.DBA_Name__c='Tester2';
        acc2.Price_Group__c=ACC_PG;
        acc2.Segment__c=ACC_SEG;
        acc2.IndustryCode__c=ACC_IC;
        acc2.Route_To_Market__c=ACC_ROUTE;
        acc2.Banner__c=ACC_BANNER;
        acc2.FSM__c=ACC_FSM;
        acc2.SAP_Ext_ID__c='12349754659';
        acc2.BillingStreet='TestSAP Street4';
        acc2.Pricebook_FinishedGoods__c=standardPB;
        acc2.Pricebook_TradeAssets__c=standardPB;
        insert acc2;


        Opportunity o=new Opportunity();
        o.AccountId=acc.Id;
        o.Amount=1000;
        o.Name=OPP_NAME;
        o.StageName='Target';
        o.CloseDate=System.today();
        insert o;
        oppIds.add(o.Id);
        oppIdsList.add(o);
        system.debug('opp'+o.Id);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }

        Product2 p1 = new Product2();
        p1.Name='Basket8789pa';
        p1.Productcode='POkaty16786';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='83945';
        p1.Material_Type__c='Basket';
        insert p1;

        Product2 p2 = new Product2();
        p2.Name='Basket8789pia';
        p2.Productcode='POkaty16786';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='83946';
        p2.Material_Type__c='Basket';
        insert p2;
        skus.add(p1.SAP_Ext_Id__c);
        skus.add(p2.SAP_Ext_Id__c);

        List<PricebookEntry> pbe=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p1.Id];
      

        List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        Quote q=new Quote();
        q.Name='Test';
        q.OpportunityId=o.Id;
        q.Representative_Account__c=acc2.Id;
        q.Pricebook2Id=standardPB;
        q.RecordTypeId=recType1[0].Id;
           test.starttest();
        insert q;
        quoteIds.add(q.Id);



        QuoteLineitem q1=new QuoteLineItem();
        q1.PricebookEntryId=pes[0].Id;
        q1.Ownership_Status__c='000';
        q1.UnitPrice=pes[0].UnitPrice;
        q1.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q1.Quantity=1.0;
        q1.Comped__c=false;


        QuoteLineitem q2=new QuoteLineItem();
        q2.PricebookEntryId=pes[0].Id;
        q2.Ownership_Status__c='000';
        q2.UnitPrice=pes[0].UnitPrice;
        q2.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q2.Comped__c=false;
        q2.Quantity=1.0;


        QuoteLineitem q3=new QuoteLineItem();
        q3.PricebookEntryId=pes[0].Id;
        q3.Ownership_Status__c='010';
        q3.UnitPrice=pes[0].UnitPrice;
        q3.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q3.Comped__c=false;
        q3.Quantity=1.0;


        QuoteLineitem q4=new QuoteLineItem();
        q4.PricebookEntryId=pes[0].Id;
        q4.Ownership_Status__c='010';
        q4.UnitPrice=pes[0].UnitPrice;
        q4.QuoteId=q.Id;
        q4.Product2Id=p2s[0].Id;
        q4.Comped__c=false;
        q4.Quantity=1.0;

        qliList.add(q1);
        qliList.add(q2);
        qliList.add(q3);
        qliList.add(q4);
        pes[0].Account_DisChan_Product2_ExtID__c='12349754659+TA+83945';
        update pes;
         insert qliList;
test.stoptest();
    }
        
    @isTest
    static void quoteItemInsertOwn(){
        List<String> quoteIds=new List<string>();
         List<String> acctIds = new List<String>();
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();

        List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
        List<PriceBookEntry> pes= NCP_testUtilityClasses.createPriceBookEntries(p2s[0].Id);

        List<String> oppIds = new List<String>();
        Set<String> skus = new Set<String>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
       
         List<Opportunity> oppIdsList = new List<Opportunity>();

        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c=ACC_TYPE;
        acc.Name=ACC_NAME;
        acc.DBA_Name__c='Tester';
        acc.Price_Group__c=ACC_PG;
        acc.Segment__c=ACC_SEG;
        acc.IndustryCode__c=ACC_IC;
        acc.Route_To_Market__c=ACC_ROUTE;
        acc.Banner__c=ACC_BANNER;
        acc.FSM__c=ACC_FSM;
        acc.SAP_Ext_ID__c='1234975465';
        acc.BillingStreet='TestSAP Street1';
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;

        Account acc2=new Account();
        acc2.Account_Type__c=ACC_TYPE;
        acc2.Name=ACC_NAME;
        acc2.DBA_Name__c='TesterDBA';
        acc2.Price_Group__c=ACC_PG;
        acc2.Segment__c=ACC_SEG;
        acc2.IndustryCode__c=ACC_IC;
        acc2.Route_To_Market__c=ACC_ROUTE;
        acc2.Banner__c=ACC_BANNER;
        acc2.FSM__c=ACC_FSM;
        acc2.SAP_Ext_ID__c='12349754659';
        acc2.BillingStreet='TestSAP Street2';
        acc2.Pricebook_FinishedGoods__c=standardPB;
        acc2.Pricebook_TradeAssets__c=standardPB;
        insert acc2;


        Opportunity o=new Opportunity();
        o.AccountId=acc.Id;
        o.Amount=1000;
        o.Name=OPP_NAME;
        o.StageName='Target';
        o.CloseDate=System.today();
        insert o;
        oppIds.add(o.Id);
        oppIdsList.add(o);
        system.debug('opp'+o.Id);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
        }

        Product2 p1 = new Product2();
        p1.Name='Basket8789pa';
        p1.Productcode='POkaty16786';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='83945';
        p1.Material_Type__c='Basket';
        insert p1;

        Product2 p2 = new Product2();
        p2.Name='Basket8789pia';
        p2.Productcode='POkaty16786';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='83946';
        p2.Material_Type__c='Basket';
        insert p2;
        skus.add(p1.SAP_Ext_Id__c);
        skus.add(p2.SAP_Ext_Id__c);

        List<PricebookEntry> pbe=[select Id,IsActive,Product2ID,Pricebook2Id,UnitPrice,UseStandardPrice,Account_DisChan_Product2_ExtID__c from PricebookEntry where Product2ID=:p1.Id];
       
        Test.startTest();
        List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        Quote q=new Quote();
        q.Name='Test';
        q.OpportunityId=o.Id;
        q.Pricebook2Id=standardPB;
        q.RecordTypeId=recType1[0].Id;
        insert q;
        q.Pricebook2Id=standardPB;
        update q;
        
        quoteIds.add(q.Id);

        Quote qt=new Quote();
        qt.Name='Test2';
        qt.OpportunityId=o.Id;
        q.Representative_Account__c=acc2.Id;
        qt.Pricebook2Id=standardPB;
        qt.RecordTypeId=recType1[0].Id;
        insert qt;
        qt.Pricebook2Id=standardPB;
        update qt;
        quoteIds.add(qt.Id);

        QuoteLineitem q1=new QuoteLineItem();
        q1.PricebookEntryId=pes[0].Id;
        q1.Quantity=1;
        q1.Ownership_Status__c='000';
        q1.UnitPrice=pes[0].UnitPrice;
        q1.QuoteId=q.Id;
        q1.Product2Id=p2s[0].Id;
        q1.Comped__c=false;
        

        QuoteLineitem q2=new QuoteLineItem();
        q2.PricebookEntryId=pes[0].Id;
        q2.Quantity=1;
        q2.Ownership_Status__c='000';
        q2.UnitPrice=pes[0].UnitPrice;
        q2.QuoteId=q.Id;
        q2.Product2Id=p2s[0].Id;
        q2.Comped__c=false;
        

        QuoteLineitem q3=new QuoteLineItem();
        q3.PricebookEntryId=pes[0].Id;
        q3.Quantity=1;
        q3.Ownership_Status__c='000';
        q3.UnitPrice=pes[0].UnitPrice;
        q3.QuoteId=qt.Id;
        q3.Product2Id=p2s[0].Id;
        q3.Comped__c=false;
        

        QuoteLineitem q4=new QuoteLineItem();
        q4.PricebookEntryId=pes[0].Id;
        q4.Quantity=1;
        q4.Ownership_Status__c='000';
        q4.UnitPrice=pes[0].UnitPrice;
        q4.QuoteId=qt.Id;
        q4.Product2Id=p2s[0].Id;
        q4.Comped__c=false;
        
        QuoteLineitem q5=new QuoteLineItem();
        q5.PricebookEntryId=pes[0].Id;
        q5.Quantity=1;
        q5.Ownership_Status__c='010';
        q5.UnitPrice=pes[0].UnitPrice;
        q5.QuoteId=qt.Id;
        q5.Product2Id=p2s[0].Id;
        q5.Comped__c=false;
        
        QuoteLineitem q6=new QuoteLineItem();
        q6.PricebookEntryId=pes[0].Id;
        q6.Quantity=1;
        q6.Ownership_Status__c='010';
        q6.UnitPrice=pes[0].UnitPrice;
        q6.QuoteId=qt.Id;
       	q6.Product2Id=p2s[0].Id;
        q6.Comped__c=false;

        
        qliList.add(q1);
        qliList.add(q2);
        qliList.add(q3);
        qliList.add(q4);
        qliList.add(q5);
        qliList.add(q6);
        pes[0].Account_DisChan_Product2_ExtID__c='1234975465+TA+83945';
        update pes;
         insert qliList;
        Test.stopTest();
    }

    
       @isTest
    static void testDeleteQuote(){
        User usr1 = new User(
            Alias               = 'saus',Email               = 'sales.user@nestle.com.invalid',EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP ISAR' ].Id,
            TimeZoneSidKey      = 'America/Los_Angeles',
            Username            = 'sales.user@nestle.com.ncp.invalid'
        );
        insert usr1;

         User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
		usr1.UserRoleId = [Select Id,Name from Userrole Where Name='FS Sales VP' limit 1].id;
            update usr1;


        System.runAs (thisUser) {
            Id standardPB=Test.getStandardPricebookId();
            account ac=[Select id,name,Pricebook_FinishedGoods__c from account where name =:'Test Account'];
            List<Opportunity> ops=[Select id,name from Opportunity where name=:OPP_NAME];
            List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
            Quote q=new Quote();
            q.Name='Test';
            q.OpportunityId=ops[0].Id;
            q.Representative_Account__c=ac.Id;
            q.Pricebook2Id=standardPB;
            q.RecordTypeId=recType1[0].Id;
            insert q;

            delete q;

    }
}
   
    @isTest 
    static void createTAChecklistTest()
    {
        Id standardPB=Test.getStandardPricebookId();
        account ac=[Select id,name,Pricebook_FinishedGoods__c from account where name =:'Test Account'];
        List<Opportunity> ops=[Select id,name from Opportunity where name=:OPP_NAME];
        List<RecordType> recType1=[Select Id,Name, DeveloperName from RecordType where DeveloperName='Quote_Trade_Asset'];
        Opportunity op = new Opportunity(Id = Ops[0].Id, Site_Readiness_Status__c =true, Recipient_Email__c ='Abc@test.com',Recipient_Name__c ='ABc');
        update op;
        Quote q=new Quote();
        q.Name='Test';
        q.Status = 'Presented';
        q.OpportunityId=ops[0].Id;
        q.Representative_Account__c=ac.Id;
        q.Pricebook2Id=standardPB;
        q.RecordTypeId=recType1[0].Id;
        q.Synced_with_Portal__c = True;
        insert q;
        
        Product2 p2 = new Product2();
        p2.Name='Test Product';
        p2.Productcode='111111';
        p2.IsActive = true;
        p2.Checklist_PowerForm_URL__c = 'http/abc.com';
        p2.SAP_Ext_Id__c='111111';
        insert p2;
        
        PricebookEntry pbe1 = new PricebookEntry(
            Pricebook2Id =standardPB ,
            Product2Id = p2.Id,
            UnitPrice = 1020,
            IsActive = true
        );  
        insert pbe1;
        
        QuoteLineitem q1=new QuoteLineItem();
        q1.PricebookEntryId=pbe1.Id;
        q1.Quantity=1;
        q1.UnitPrice=22;
        q1.QuoteId=q.Id;
        q1.Product2Id=p2.Id;
        q1.Comped__c=false;
        
        insert q1;
        
        List<Quote> quoteLst = [SELECT Id, Status from Quote WHERE Id =:q.Id ];
        
        Test.startTest();
 		quoteLst[0].Status ='Accepted';
        update quoteLst;
        Test.stopTest();
    }
}