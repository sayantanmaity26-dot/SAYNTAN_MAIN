/*
 @Author:-Rohith Ballal,Vinod Puvvada
 @Date Created :- 1st October, 2019
 @Description :- Test Class to cover AccountService
*/

@IsTest(seeAllData=false)
private class AccountServices_Test {
    public static string ACC_NAME='Account ';
    public static final String ACC_TYPE=  'Prospect Account';
    public static string REGION='F50';
    public static final String ROUTE_TO_MARKET=  'Direct Only';
    public static final String INDUSTRY_CODE=  '061113';
    public static User u;
    public static User user1;

    @isTest
    static void checkAccountTeam()
    {   
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<Account> ResAcc = new List<Account>();
        AccountTeamMember atm1 = new AccountTeamMember(AccountId=LstAcc[0].id,TeamMemberRole='NAE',UserId=UserInfo.getUserId());
        insert atm1;
        ResAcc=AccountServices.checkAccountTeam(LstAcc);
        ResAcc =[select id from Account where Id=:ResAcc[0].Id];
        system.assertequals(1, ResAcc.size());
    }

      @isTest
    static void createPriceBook()
    {
         
        User usr=[SELECT Id from User where  Id = :UserInfo.getUserId()];
        System.runAs(usr)
        {
            List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
            System.debug('Prodcuts' +p2s);
             List<Account> LstAcc1 =  NCP_testUtilityClasses.createAccounts();
            LstAcc1[0].SAP_Ext_ID__c='78697963';
            update LstAcc1[0];
             system.assertequals(5, LstAcc1.size());
        }
        
    }
 
    @isTest
    static void createPriceBook2()
    {
         Profile profileId = [SELECT Id FROM Profile where Name='Integration' LIMIT 1];
      User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True And Username LIKE 'cpiintegration%' Limit 1];
      System.runAs(thisUser)
        {
            List<Product2> p2s = NCP_testUtilityClasses.createBaskets();
            p2s[1].Material_Type__c ='ZGNV';
            update p2s[1];
             List<Account> LstAcc1 =  NCP_testUtilityClasses.createAccounts();
            LstAcc1[0].SAP_Ext_ID__c='';
            update LstAcc1[0];
            Id RelAcc_BillTo_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Onboarding_Bill_To').getRecordTypeId();
            Related_Account__c relAcc = new Related_Account__c(RecordTypeId=RelAcc_BillTo_RTId, Primary_Account__c=LstAcc1[0].Id);
            insert relAcc;
            LstAcc1[0].SAP_Ext_ID__c='78697969';
            update LstAcc1[0];
            List<PriceBookEntry> Pbe =NCP_testUtilityClasses.createPriceBookEntries(p2s[1].Id);
            LstAcc1[0].SAP_Ext_ID__c='7899997969';
            update LstAcc1[0];
        } 
        
    }


    @isTest
    static void testCreatePriceBook() {
        //Call Test Method to create an User
        createTestUser();
        GroupMember gm = new GroupMember(
            GroupId = [ Select Id From Group Where DeveloperName='NCP_Users' ][0].Id,
            UserOrGroupId = u.Id
        );
        insert gm;

        Test.startTest();
            System.runAs(u) {
                List<Account> acctList =  NCP_testUtilityClasses.createAccounts();
                System.assertequals(5, acctList.size());
            }
        Test.stopTest();
    }

    @isTest
    static void testUpdateRecordType() {
        
        //Call Test Method to create an User
        createTestUser();
        
        GroupMember gm = new GroupMember(
            GroupId = [ Select Id From Group Where DeveloperName='NCP_Users' ][0].Id,
            UserOrGroupId = u.Id
        );
        insert gm;

        Test.startTest();
            System.runAs(u) {
                List<Account> acctList = new List<Account>();
                for ( Integer i = 0; i < 5; ++i ) {
                    acctList.add( new Account(
                        Name = ACC_NAME + String.valueOf(i),
                        Account_Type__c = ACC_TYPE,
                        Banner__c = 'B0001',
                        Price_Group__c = 'UJ',
                        Region__c = 'F50',
                        Route_To_Market__c = 'Unknown',
                        Segment__c = '0611',
                        Onboarding_Notes__c='Test',
                        FSM__c='FSM9999',
                        IndustryCode__c = '061113',
                        Pricing_Notes__c='Aramark SBC RG ONLY - BB'
                    ) );
                }
                insert acctList;
                /*System.assertequals( 0, [ SELECT count()
                                            FROM Account
                                           WHERE RecordTypeId = :Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId() ] );*/
            }
        Test.stopTest();
    }
    @isTest
    static void checkRelatedAccount()
    {   Profile profileId = [SELECT Id FROM Profile where Name='Integration' LIMIT 1];
     User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True And Username LIKE 'cpiintegration%' Limit 1];
     System.runAs(thisUser)
        { Test.startTest();
        Account acct = new Account(
                        Name = ACC_NAME,
                        Account_Type__c = ACC_TYPE,
                        Banner__c = 'B0001',
                        Price_Group__c = 'UJ',
                        Region__c = 'F50',
                        Route_To_Market__c = 'Unknown',
                        Segment__c = '0611',
                        Onboarding_Notes__c='Test',
                        FSM__c='FSM9999',
                        IndustryCode__c = '061113',
                        Pricing_Notes__c='Aramark SBC RG ONLY - BB') ;
                
                insert acct;
        
        List<Related_Account__c> LstRelatedAcc =  NCP_testUtilityClasses.createRelatedAccounts(acct.Id);
            system.debug('#LstRelatedAcc'+LstRelatedAcc);
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        acct.RecordTypeId=AccRTId;
        acct.SAP_Ext_ID__c ='568892411';
        update acct;
            AccountServices.deleteRelatedAccountBillTo(acct.Id);
         Test.stopTest();
        }
        
    }
    
    @isTest
    static void checkreplaceRAPlaceHolders()
    {   
        List<Related_Account__c> daRAs =  new List<Related_Account__c>();
        
        Id RelAcc_Dis_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Related_Accounts').getRecordTypeId();
        Profile profileId = [SELECT Id FROM Profile where Name='Integration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id AND Username LIKE 'cpiintegration%' Limit 1];
        
        System.runAs(thisUser)
        {
            //Get Related Account Placeholder from Custom Label
            String rAPlaceHolderName = System.Label.Related_Account_Placeholder;
            
            List<Account> accs= NCP_testUtilityClasses.createAccounts();
            accs[0].Name = 'Related PlaceHolder DBA - Do Not Edit';
            accs[0].sap_Ext_Id__c = rAPlaceHolderName;
            update accs;
            Account acct = new Account(
                Name = ACC_NAME,
                Account_Type__c = ACC_TYPE,
                Banner__c = 'B0001',
                Price_Group__c = 'UJ',
                Region__c = 'F50',
                Route_To_Market__c = 'Unknown',
                Segment__c = '0611',
                Onboarding_Notes__c='Test',
                FSM__c='FSM9999',
                IndustryCode__c = '061113',
                Pricing_Notes__c='Aramark SBC RG ONLY - BB') ;
            
            insert acct;
            
            daRAs.add( new Related_Account__c(Primary_Account__c= acct.Id,RecordTypeId = RelAcc_Dis_RTId, 
                                              SAP_Ext_Id__c = '12121+1234191239+RE', Broadliner_Customer_Number__c ='151515',
                                              Distributor_Active__c = 'yes',Related_Account__c = acct.Id )) ;
            
            if(!daRAs.isEmpty())
            {
                insert daRAs;
            }
            
            Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
            Test.startTest();
            acct.RecordTypeId=AccRTId;
            acct.SAP_Ext_ID__c ='1234191239';
            update acct;
            
            //Updating the Account For replaceRAPlaceHoldersUpdate Method
            acct.SAP_Ext_ID__c ='123419123925';
            update acct;
            Test.stopTest();           
         //   System.assertEquals(acct.Id, daRAs[0].Related_Account__c);
        }
    }
    
    @isTest
    static void replaceRAUpdateDelete(){
        List<Related_Account__c> daRAs =  new List<Related_Account__c>();
        List<Account> accs = new List<Account>();
        Id RelAcc_Dis_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Related_Accounts').getRecordTypeId();
        String rAPlaceHolderName = System.Label.Related_Account_Placeholder;
        
        //Call Test Method to create an User
        createTestUser();
        
        GroupMember gm1 = new GroupMember(
            GroupId = [ Select Id From Group Where DeveloperName='NCP_Users' ][0].Id,
            UserOrGroupId = u.Id
        );
        insert gm1;

        Test.startTest();
            System.runAs(u) {
            //Get Related Account Placeholder from Custom Label
            
            accs.add(new Account(
                Name = 'Related PlaceHolder',
                Account_Type__c = ACC_TYPE,
                SAP_Ext_Id__c= rAPlaceHolderName,
                Order_Block_Status__c= 'Placeholder Related Account ,Do Not Edit',
                Pricing_Notes__c='Aramark SBC RG ONLY - BB')) ;
            
            accs.add(new Account(
                Name = 'Acc 1',
                SAP_Ext_Id__c= '1591593698',
                Account_Type__c = ACC_TYPE,
                Banner__c = 'B0001',
                Price_Group__c = 'UJ',
                Region__c = 'F50',
                Route_To_Market__c = 'Unknown',
                Segment__c = '0611',
                Onboarding_Notes__c='Test',
                FSM__c='FSM9999',
                IndustryCode__c = '061113',
                Pricing_Notes__c='Aramark SBC RG ONLY - BB')) ;
            
            insert accs;
            
            daRAs.add( new Related_Account__c(Primary_Account__c= accs[1].Id,RecordTypeId = RelAcc_Dis_RTId, 
                                              SAP_Ext_Id__c = '12121+1591593698+RE', Broadliner_Customer_Number__c ='151515',
                                              Distributor_Active__c = 'yes',Related_Account__c = accs[0].Id )) ;
            
            if(!daRAs.isEmpty())
            {
                insert daRAs;
            }
            

                 delete accs[1];
            }
       
        Test.stopTest();

         
        System.assertEquals(accs[0].Id, daRAs[0].Related_Account__c);
        
        
    }
    
    /* 
     The below method is for to create the data SetUp for this test Class
    */ 
    
    @isTest
    static void createTestUser() {
        
        u = new User(
            Alias               = 'cinte',
            Email               = 'cpi.test@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'CPI',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Integration',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='System Administrator' ].Id,
            TimeZoneSidKey      = 'America/Los_Angeles',
            Username            = 'cpi.test@nestle.com.ncp.invalid'
        );
        insert u;
       user1= new User(
            Alias               = 'np',
            Email               = 'cpi.test@nestle.com.invalid1',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'CPI',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'sales',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = 'America/Los_Angeles',
            Username            = 'np.test@nestle.com.ncp.invalid'
        );
        insert user1;
        
      }
    @isTest
    public static void testGenarateMG5BrandDataTest(){
         // Create Account records by calling utility method
        List<Account> LstAcc =  TestDataFactory.createAccounts();
        Map<Id,Account> oldMap= new  Map<Id,Account>();
        Map<Id,Account> newMap= new  Map<Id,Account>();
        for(Account acc:LstAcc){
            oldMap.put(acc.id,acc);
            acc.Brands__c='BR0007';
            acc.Approved_For_Frapp__c=false;
            newMap.put(acc.id,acc);
          }
        update newMap.Values();
        Test.StartTest();
        AccountServices.generateMG5BrandData(oldMap,newMap);
        Test.StopTest();
        
    }
    public static void SaleOrgAndDistChannelUpdationTest()
    {
         Profile profileId = [SELECT Id FROM Profile where Name='NCP Sales' LIMIT 1];
        
         createTestUser();
     
        System.runAs(user1)
        { Test.startTest();
        Account acct = new Account(
                        Name = 'ACC_NAME',
                        Account_Type__c = ACC_TYPE,
                        Banner__c = 'B0001',
                        Price_Group__c = 'UJ',
                        Region__c = 'F50',
                        Route_To_Market__c = 'Unknown',
                        Segment__c = '0611',
                        Onboarding_Notes__c='Test',
                        FSM__c='FSM9999',
                        Brands__c='BR0007',
                        IndustryCode__c = '061113',
                        Pricing_Notes__c='Aramark SBC RG ONLY - BB') ;
                
                insert acct;
        
        
         Test.stopTest();
    }
    }
    @isTest
    //This Test method is created as Part of NCPSL-23571
    public static void SentEmailToDigitalTeam(){
        
        { Test.startTest();
        Account acct = new Account(
                        Name = 'ACC_NAME',
                        Account_Type__c = ACC_TYPE,
                        Banner__c = 'B0001',
                        Price_Group__c = 'UJ',
                        Region__c = 'F50',
                        Route_To_Market__c = 'Unknown',
                        Segment__c = '0611',
                        Onboarding_Notes__c='Test',
                        FSM__c='FSM9999',
                        Brands__c='BR0007',
                        IndustryCode__c = '061113',
                        CSF_Submitted_Email__c ='noreply@example.com',
                        Pricing_Notes__c='Aramark SBC RG ONLY - BB');
                       
                       
                insert acct;
                  acct.SAP_Ext_ID__c = 'SAP7890';
                  update acct;
    
               Test.stopTest();
        }
    }
   
    @isTest
      // This Test method is added as part of NCPSL-24002
    static void testSyncSAPandNPSStatus() {
        List<Account> accounts = new List<Account>{
            new Account(Name = 'Acc Blank', Account_Status__c = null, NCP_Account_Status__c = 'Active'),
            new Account(Name = 'Acc Active', Account_Status__c = 'Inactive', NCP_Account_Status__c = 'Terminated'),
            new Account(Name = 'Acc Inactive', Account_Status__c = 'Active', NCP_Account_Status__c = 'Active'),
            new Account(Name = 'Acc Wrong NCP', Account_Status__c = 'Active', NCP_Account_Status__c = 'Terminated')
        };
        insert accounts;

        accounts[0].Account_Status__c = null;
        accounts[1].Account_Status__c = 'Active';
        accounts[2].Account_Status__c = 'Inactive';
        accounts[3].Account_Status__c = 'Active';
        update accounts;

        Map<Id, Account> oldMap = new Map<Id, Account>([
            SELECT Id, Account_Status__c, NCP_Account_Status__c FROM Account WHERE Id IN :accounts
        ]);
        AccountServices.SyncSAPandNPSStatus(accounts, oldMap);

        List<Account> updatedAccounts = [SELECT Id, Account_Status__c, NCP_Account_Status__c FROM Account WHERE Id IN :accounts];

        //System.assertEquals('Active', updatedAccounts[1].NCP_Account_Status__c);
        //System.assertEquals('Terminated', updatedAccounts[2].NCP_Account_Status__c);
        //System.assertEquals('Active', updatedAccounts[3].NCP_Account_Status__c);
        //System.assertEquals('Active', updatedAccounts[0].NCP_Account_Status__c);
    }

}