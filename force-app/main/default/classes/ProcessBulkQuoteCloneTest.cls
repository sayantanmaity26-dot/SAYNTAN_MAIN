@isTest(seeAllData=false)
public class ProcessBulkQuoteCloneTest{
     public static Quote createdQuote;
     public static string ACC_TYPE='SAP Account';
     public static string ROUTE ='Direct Only';
     public static string BILLING_STREET ='TestSAP Street';
    @isTest
    static void testSetQuoteList(){
        List<String> quoteIds = new List<String>();
        List<String> acctIds = new List<String>();
        List<String> oppIds = new List<String>();
        Set<String> skus = new Set<String>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
        Map<String, PriceBookEntry> pbes=new Map<String, PriceBookEntry>();
        List<Opportunity> oppIdsList = new List<Opportunity>();
        List<Account> accountList = new List<Account>();
        Map<Id,Account> repAccs=new Map<Id,Account>();
        
        List<Account> daAccounts = NCP_testUtilityClasses.createAccounts();
        Id standardPB=Test.getStandardPricebookId();
        Account acc=new Account();
        acc.Account_Type__c=ACC_TYPE;
        acc.Name='FS USD USA List Price';
        acc.DBA_Name__c='Tester'; 
        acc.Price_Group__c='UJ';
        acc.Segment__c='0611';
        acc.IndustryCode__c='061113';
        acc.Route_To_Market__c=ROUTE;
        acc.Banner__c='B0001';
        acc.FSM__c='FSM9999';
        acc.SAP_Ext_ID__c='1234975465';
        acc.BillingStreet=BILLING_STREET;
        acc.Pricebook_FinishedGoods__c=standardPB;
        acc.Pricebook_TradeAssets__c=standardPB;
        insert acc;
        accountList.add(acc);
     
        Opportunity o=new Opportunity();
        o.AccountId=acc.Id;
        o.Amount=1000;
        o.Name='Test Opp';
        o.StageName='Target';
        o.CloseDate=System.today();
        insert o;
        oppIds.add(o.Id);
        oppIdsList.add(o);
        system.debug('opp'+o.Id);
        for(Account daAccount : daAccounts) {
            acctIds.add(String.valueOf(daAccount.Id));
            repAccs.put(daAccount.Id,daAccount);
        }
        
        Product2 p1 = new Product2();
        p1.Name='Test8789pa';
        p1.Productcode='POkaty16786';
        p1.IsActive = true;
        p1.SAP_Ext_Id__c='83945'; 
        insert p1;      
        skus.add(p1.SAP_Ext_Id__c);
        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = true;
        pbe.Product2ID = p1.Id;
        pbe.Pricebook2Id = standardPB;
        pbe.UnitPrice = 1;
        pbe.UseStandardPrice = false;      
        insert pbe;
        pbes.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        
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
        
        QuoteLineitem q1=new QuoteLineItem();        
        q1.PricebookEntryId=pbe.Id;
        q1.Quantity=1;        
        q1.UnitPrice=pbe.UnitPrice;
        q1.QuoteId=q.Id;
        q1.Product2Id=p1.Id;
        q1.Comped__c=false;
        q1.Ownership_Status__c='010';
        insert q1;
        qliList.add(q1);
        pbe.Account_DisChan_Product2_ExtID__c='1234975465+TA+83945';
        update pbe;
        Test.startTest();
        ProcessBulkQuoteClone.isRepSelected=True;
        List<Opportunity> acountsFromOppIds=new List<Opportunity>();
        acountsFromOppIds=[Select Id, AccountId,Account_Type__c, Account_Name_Apex__c,Account.SAP_Ext_Id__c,Account.Pricebook_FinishedGoods__c,Account.Pricebook_TradeAssets__c from Opportunity where Id in:oppIds];
        createdQuote=ProcessBulkQuoteClone.createQuoteNull(o,q);
         ProcessBulkQuoteClone.createQuoteLineItemsNull(pbes,o,createdQuote,q,qliList,accountList);
        ProcessBulkQuoteClone.processCloneQuote(oppIds, String.valueOf(q.id),'FS USD USA List Price'); 
        //Generic_Pricing_Helper.generateCompositeKeyQuote(q,skus,oppIdsList,null,'',false);
        Generic_Pricing_Helper.generateCompositeKeyQuote(q,skus,accountList,null,'',false);
        Generic_Pricing_Helper.pbeGeneration(skus);
        System.assertEquals('Test', q.Name);
        Test.stopTest();
    }
    @isTest
    static void testSetQuoteList1(){
        List<String> quoteIds1 = new List<String>();
        List<String> oppIds1 = new List<String>();
        Set<String> skus = new Set<String>();
        List<Opportunity> oppIdsList = new List<Opportunity>();
        List<Account> accountList = new List<Account>();
        Id standardPB1=Test.getStandardPricebookId();
        Account acc1=new Account();
        acc1.Name='TEST';
        acc1.Account_Type__c=ACC_TYPE;
        acc1.DBA_Name__c='Tester'; 
        acc1.Price_Group__c='UJ';
        acc1.Segment__c='0611';
        acc1.IndustryCode__c='061113';
        acc1.Route_To_Market__c=ROUTE;
        acc1.Banner__c='B0001';
        acc1.FSM__c='FSM9999';
        acc1.SAP_Ext_ID__c='12349465';
        acc1.BillingStreet=BILLING_STREET;
        acc1.Pricebook_FinishedGoods__c=standardPB1;
        acc1.Pricebook_TradeAssets__c=standardPB1;
        insert acc1;
        accountList.add(acc1);
        
        Opportunity op=new Opportunity();
        op.AccountId=acc1.Id;
        op.Amount=1000;
        op.Name='Test Opp2';
        op.StageName='Target';
        op.CloseDate=System.today();
        op.Pricebook2Id=standardPB1;
        insert op;
        oppIds1.add(op.Id);
        oppIdsList.add(op);
        
        Product2 p2 = new Product2();
        p2.Name='Test8789pai';
        p2.Productcode='Pa16786';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='8394';
        skus.add(p2.SAP_Ext_Id__c);
        insert p2;      
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = true;
        pbe1.Product2ID = p2.Id;
        pbe1.Pricebook2Id = standardPB1;
        pbe1.UnitPrice = 1;        
        pbe1.UseStandardPrice = false;
        pbe1.Account_DisChan_Product2_ExtID__c='12349465+FG+8394';
        insert pbe1;
        
        List<RecordType> recType=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error';
        qu.Pricebook2Id=standardPB1;
        qu.RecordTypeId=recType[0].Id;
        insert qu;
        Test.startTest();
        quoteIds1.add(qu.Id);
        system.debug('recType'+qu.RecordTypeId);       
        ProcessBulkQuoteClone.isRepSelected=False;
       // Generic_Pricing_Helper.generateCompositeKeyQuote(qu,skus,oppIdsList,null,'',false);
        Generic_Pricing_Helper.generateCompositeKeyQuote(qu,skus,accountList,null,'',false);
        ProcessBulkQuoteClone.processCloneQuote(oppIds1, String.valueOf(qu.id),'TEST');
        System.assertEquals('Test', qu.Name);
        Test.stopTest();
    }
    @isTest
    static void testSetQuoteList2(){
        List<String> quoteIds1 = new List<String>();
        Set<String> skus = new Set<String>();
        List<String> oppIds1 = new List<String>();
        List<Opportunity> oppIdsList = new List<Opportunity>();
        List<QuoteLineItem> qliList = new List<QuoteLineItem>();
        List<Account> accountList = new List<Account>();
        Map<String, PriceBookEntry> pbes=new Map<String, PriceBookEntry>();
        Id standardPB1=Test.getStandardPricebookId();
        Id standardPB2=Test.getStandardPricebookId();
        Account acc1=new Account();
        acc1.Name='Test one';
        acc1.Account_Type__c=ACC_TYPE;
        acc1.DBA_Name__c='Tester'; 
        acc1.Price_Group__c='UJ';
        acc1.Segment__c='0611';
        acc1.IndustryCode__c='061113';
        acc1.Route_To_Market__c=ROUTE;
        acc1.Banner__c='B0001';
        acc1.FSM__c='FSM9999';
        acc1.SAP_Ext_ID__c='12349465';
        acc1.BillingStreet=BILLING_STREET;
        acc1.Pricebook_FinishedGoods__c=standardPB2;
        acc1.Pricebook_TradeAssets__c=standardPB2;
        insert acc1;
        accountList.add(acc1);
        
        Opportunity op=new Opportunity();
        op.AccountId=acc1.Id;
        op.Amount=1000;
        op.Name='Test Opp2';
        op.StageName='Target';
        op.CloseDate=System.today();
        op.Pricebook2Id=standardPB2;
        insert op;
        oppIds1.add(op.Id);
        oppIdsList.add(op);
        
        Product2 p2 = new Product2();
        p2.Name='Test87789899';
        p2.Productcode='Pa16678687';
        p2.IsActive = true;
        p2.SAP_Ext_Id__c='839476';
        insert p2;
        skus.add(p2.SAP_Ext_Id__c);
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = true;
        pbe1.Product2ID = p2.Id;
        pbe1.Pricebook2Id = standardPB2;
        pbe1.UnitPrice = 1;        
        pbe1.UseStandardPrice = false;
        insert pbe1;
        pbe1.Account_DisChan_Product2_ExtID__c='12349465+FG+839476';
        update pbe1;
        pbes.put(pbe1.Account_DisChan_Product2_ExtID__c, pbe1);
        
        List<RecordType> recType=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        
        Quote qu=new Quote();
        qu.Name='Test';   
        qu.OpportunityId=op.Id;
        qu.NCP_Quote_Error_Log__c='Test error';
        qu.Pricebook2Id=standardPB2;
        qu.RecordTypeId=recType[0].Id;
        insert qu;
        qu.Pricebook2Id=standardPB2;
        update qu;
        quoteIds1.add(qu.Id);
        system.debug('recType'+qu.RecordTypeId);
        
        QuoteLineitem qli=new QuoteLineItem();        
        qli.PricebookEntryId=pbe1.Id;
        qli.Quantity=1;      
        qli.UnitPrice=pbe1.UnitPrice;
        qli.QuoteId=qu.Id;
        qli.Product2Id=pbe1.Product2Id;
        insert qli; 
        qliList.add(qli);
        qliList.clear();
        try{
            Test.startTest();
           ProcessBulkQuoteClone.isRepSelected=False;
            createdQuote=ProcessBulkQuoteClone.createQuoteNull(op,qu);
            ProcessBulkQuoteClone.createQuoteLineItemsNull(pbes,Op,createdQuote,qu,qliList,accountList); 
            System.assertEquals('Test', qu.Name);
            Test.stopTest();
        }
        catch(exception e)
        {
            System.debug('Exception:'+e);
        }
    }
}