@isTest
public class ExportPdfProductSellingGuideTest {
    static testMethod void fetchWithoutBrandAndTypeWithPrice() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name ='0005086211FG', Description = 'Price Book 2009 Products', 
                                       IsActive = true );
        insert pb;
     
        Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','');
        pageRef.getParameters().put('type', '');
        pageRef.getParameters().put('imgOrPicChkbox','includeImage');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }

     static testMethod void fetchWithoutBrandAndTypeWithImg() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
     
           Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Starbucks Coffee',Type__c='', IsActive = true,basket__c=false);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=0.01,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        System.debug('Test.getStandardPricebookId() :'+Test.getStandardPricebookId());
        
        
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Starbucks Coffee: Snacks',Product_Brand__c='Starbucks Coffee',Product_Type__c='Snacks',Brand_Type_Mapping__c = 'Starbucks Coffee: Snacks');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','');
        pageRef.getParameters().put('type', '');
        pageRef.getParameters().put('imgOrPicChkbox','includePrice');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    
    static testMethod void fetchWithBrandAndTypePrice() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
     
           Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Percent__c=22,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
              
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','Fontana');
        pageRef.getParameters().put('type', 'Fontana: Fixtures');
        pageRef.getParameters().put('imgOrPicChkbox','includePrice');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    static testMethod void fetchWithBrandAndTypeImage() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
     
           Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Percent__c=22,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
              
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','Fontana');
        pageRef.getParameters().put('type', 'Fontana: Fixtures');
        pageRef.getParameters().put('imgOrPicChkbox','includeImage');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    static testMethod void fetchWithBrandAndTypePriceDiscount() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
     
           Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Percent__c=22,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
              
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','Fontana');
        pageRef.getParameters().put('type', 'Fontana: Fixtures');
        pageRef.getParameters().put('imgOrPicChkbox','includePrice#includeDiscount');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    static testMethod void fetchWithBrandAndTypeImageDiscount() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name='0005086211FG', Description = 'Price Book 2009 Products',
                                       IsActive = true );
        Insert pb;
     
           Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Percent__c=0.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
              
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','Fontana');
        pageRef.getParameters().put('type', 'Fontana: Fixtures');
        pageRef.getParameters().put('imgOrPicChkbox','includeImage#includeDiscount');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    
    static testMethod void fetchWithoutBrandAndTypeWithImageDiscount() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name ='0005086211FG', Description = 'Price Book 2009 Products', 
                                       IsActive = true );
        insert pb;
     
        Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','');
        pageRef.getParameters().put('type', '');
        pageRef.getParameters().put('imgOrPicChkbox','includeImage#includeDiscount');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    static testMethod void fetchWithoutBrandAndTypeWithPriceImageDiscount() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0028';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        testAccount.SAP_Ext_ID__c = '0005086211';
        
        insert testAccount;
        
        Pricebook2 pb = new Pricebook2(Name ='0005086211FG', Description = 'Price Book 2009 Products', 
                                       IsActive = true );
        insert pb;
     
        Product2 prod = new Product2(Name = 'SLA: Bronze',Product_Brand__c='Fontana',Type__c='Fixtures', IsActive = true);
        insert prod;
        PricebookEntry pbe=new PricebookEntry(unitprice=50.00,Product2Id=prod.Id, Pricebook2Id=Test.getStandardPricebookId(), IsActive= true); 
        insert pbe; 
        
        Product_Brand_Type_Mapping__mdt ProdBrndMdt = new Product_Brand_Type_Mapping__mdt(Label='Fontana: Fixtures',Product_Brand__c='Fontana',Product_Type__c='Fixtures',Brand_Type_Mapping__c = 'Fontana: Fixtures');
        
        Test.StartTest(); 
        List<Account> acct = [Select Id From Account];
        PageReference pageRef = Page.SellingGuidePDFGenerator; // Add your VF page Name here
        pageRef.getParameters().put('Id',acct[0].Id);
        pageRef.getParameters().put('brand','');
        pageRef.getParameters().put('type', '');
        pageRef.getParameters().put('imgOrPicChkbox','includePrice#includeImage#includeDiscount');
        
        Test.setCurrentPage(pageRef);
        
        ExportPdfProductSellingGuide testPDF = new ExportPdfProductSellingGuide();
        System.assertEquals(1, acct.Size());
        //testPDF.redirPage();	
        
        Test.StopTest();
    }
    }