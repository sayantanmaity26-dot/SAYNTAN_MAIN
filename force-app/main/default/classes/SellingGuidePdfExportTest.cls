@isTest
public class SellingGuidePdfExportTest {
    @testSetup static void createData(){
        List<Account> lstAcc=new List<Account>();
        //Create account
        for(Integer cnt=0;cnt<2;cnt++)
        {
            lstAcc.add(new Account(Name = 'Test Acc'+cnt,Segment__c='0611',IndustryCode__c = '061113',
                                   Account_Type__c='SAP Account'));
        }
        
        insert lstAcc;
        
        Opportunity opp = new Opportunity(Name='test Oppty',CloseDate=system.today(),
                                          StageName = 'Target');
        insert opp;
    }
    
    @isTest
    static void createPDFTest()
    {
        List<Account> acclst=[SELECT Id FROM Account];
        List<Opportunity> oppLst=[SELECT Id FROM Opportunity];
        string band='Starbucks Coffee';
        string type='Starbucks Coffee: Coffee Filters';
        List<string> imgOrPic=new List<String>{'includePrice'};
        SellingGuidePdfExport.createPdf(acclst[0].Id,band,type,imgOrPic,'pdf');        
        delete acclst[0];
        Test.startTest();
        SellingGuidePdfExport.createPdf(acclst[0].Id,band,type,imgOrPic,'pdf');
        SellingGuidePdfExport.createPdf(oppLst[0].Id,band,type,imgOrPic,'pdf'); 
        System.assertEquals(2, acclst.size());
        Test.stopTest();
        
    }
    
    @isTest
    static void createPDFTest1()
    {
        List<Account> acclst=[SELECT Id FROM Account];
        List<Opportunity> oppLst=[SELECT Id FROM Opportunity];
        string band='Starbucks Coffee';
        string type='Starbucks Coffee: Coffee Filters';
        List<string> imgOrPic=new List<String>{'includePrice'};
        acclst[0].NCP_Representative_Account__c = True;
        update acclst[0]; 
        SellingGuidePdfExport.createPdf(acclst[0].Id,band,type,imgOrPic,'pdf');
        delete acclst[0];
        Test.startTest();        
        SellingGuidePdfExport.createPdf(acclst[0].Id,band,type,imgOrPic,'pdf');
        SellingGuidePdfExport.createPdf(oppLst[0].Id,band,type,imgOrPic,'pdf');
        System.assertEquals(2, acclst.size());
        Test.stopTest();
        
    }
    
    @isTest
    static void brandTypeUrlTest()
    {
        List<string> band=new List<string>{'Starbucks Coffee'};
        Test.startTest();
        SellingGuidePdfExport.getBrands();
        SellingGuidePdfExport.getTypes();
        SellingGuidePdfExport.getUrl();
        SellingGuidePdfExport.getMetaTypes(band);
        System.assertEquals(1, band.size());
        Test.stopTest();
        
    }
    
    
   // Added as a part of NCPSL-15675 in 4.1.04 release
   
    static testMethod void csvWithoutBrandAndType() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='SAP Account';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name ='0005086211FG', Description = 'Price Book 2009 Products', 
                                       IsActive = true );
        insert pb;
        
        Product2 prod = new Product2(Name = 'SLA: Bronze',Description = 'My test Product',
                                     Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        
        SellingGuidePdfExport.createCsv(acct[1].Id,'','','csv');
        System.assertEquals(3, acct.Size());
        Test.StopTest();
    }
    
   
    static testMethod void csvWithBrandAndType() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='SAP Account';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
        
        Product2 prod = new Product2(Name = 'SLA: Bronze',Description = 'My test Product',
                                     Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        SellingGuidePdfExport.createCsv(acct[1].Id,'Fontana','Fontana: Fixtures','csv');
        System.assertEquals(3, acct.Size());
        Test.StopTest();
    }
    
    static testMethod void csvWithBrandWithoutType() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='SAP Account';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name ='0005086211FG', Description = 'Price Book 2009 Products', 
                                       IsActive = true );
        insert pb;
        
        Product2 prod = new Product2(Name = 'SLA: Bronze',Description = 'My test Product',
                                     Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        SellingGuidePdfExport.createCsv(acct[1].Id,'Fontana','','csv');
        System.assertEquals(3, acct.Size());
        Test.StopTest();
    }
}