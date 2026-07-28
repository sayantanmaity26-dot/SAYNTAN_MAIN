/*
 @Author:-Hitesh Mittal
 @Date Created :- 11th Feb, 2020
 @Description :- Test Class to cover AccountTeamService
*/

@isTest
public class AccountTeamServices_Test {
    //Below section is added to improve SonarQube issues
    public static final string TIMEZONESIDKEY='America/Los_Angeles'; 
    public static final string USERNAME='sales.user@nestle.com.ncp.invalid'; 
    @isTest
    static void accountTeamRecordCreate()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        AccountTeamMember accTeamRec = new AccountTeamMember();
        accTeamRec.AccountId =LstAcc[0].Id;
        accTeamRec.TeamMemberRole='ROS';
        accTeamRec.UserId=userInfo.getUserId();
        User usr1 = new User(
            Alias               = 'saus',
            Email               = 'sales.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = TIMEZONESIDKEY,
            Username            = USERNAME
        );
        insert usr1;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        System.runAs (thisUser) {
			usr1.UserRoleId = [Select Id,Name from Userrole Where Name='FS Sales VP'].id;
            update usr1;
     	AccountTeamServices_Test.insertUserToGroup(usr1.Id);
        }
        AccountTeamMember accTeamRec1 = new AccountTeamMember();
        accTeamRec1.AccountId =LstAcc[0].Id;
        accTeamRec1.TeamMemberRole='ROS';
        accTeamRec1.UserId=usr1.Id;
        insert accTeamRec1;
        System.runAs (usr1) {
        Test.StartTest();
          try{
        insert accTeamRec;
        LstAcc[0].Price_Group__c='UK';
        Update LstAcc;
        accTeamRec.TeamMemberRole='BDM';
        insert accTeamRec;
        }
        catch(Exception e){
            System.debug('Exception'+e);
        }
         //System.assertEquals(5, LstAcc.Size());
         Test.StopTest();}
     } 
    @isTest
    static void accountTeamRecordUpdate()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        User usr1 = new User(
            Alias               = 'saus',
            Email               = 'sales1.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User1',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = TIMEZONESIDKEY,
            Username            = USERNAME
        );
        insert usr1;
        LstAcc[0].OwnerId=usr1.Id;
        update LstAcc;
        AccountTeamMember accTeamRec = new AccountTeamMember();
        accTeamRec.AccountId =LstAcc[0].Id;
        accTeamRec.TeamMemberRole='BDM';
        accTeamRec.UserId=usr1.Id;
        insert accTeamRec;
        System.runAs (usr1) {
                 Test.StartTest();
          try{
              List<AccountTeamMember> accteamMember =[select Id,TeamMemberRole from AccountTeamMember where Id  =: accTeamRec.Id limit 1]; 
              accteamMember[0].TeamMemberRole='ROS';
              system.debug('##accteamMemberbefore'+accteamMember);
        	  Update accteamMember;  
              LstAcc[0].Price_Group__c='UK';
        	  Update LstAcc;
              accteamMember[0].TeamMemberRole='BDM';
              Update accteamMember;
              accteamMember[0].TeamMemberRole='ROS';
              Update accteamMember;
              system.debug('##accteamMemberafter'+accteamMember);
        }
        catch(Exception e){
            System.debug('Exception'+e);
        }
         //System.assertEquals(5, LstAcc.Size());
         Test.StopTest();}
     }
    @isTest
    static void roleAccountTeamRecordUpdate(){
        List<User> userList = new List<User>{
            new User( Alias = 'manager', Email = 'manager.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'Manager', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    UserRoleId= [ Select Id From UserRole Where DeveloperName='Sr_Manager_West'].Id,
                    TimeZoneSidKey = 'America/Los_Angeles', Username = 'manager.test@nestle.com.ncp.invalid'),
			new User( Alias = 'srmanage', Email = 'srmanager.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'SrManager', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    UserRoleId= [ Select Id From UserRole Where DeveloperName='FS_Director_West_1'].Id,
                     TimeZoneSidKey = 'America/Los_Angeles', Username = 'srmanager.test@nestle.com.ncp.invalid')};
        insert userList;
        Test.startTest();

        System.runAs(userList[0]){
            Account acct1 = new Account( Name = 'A Prospect', Account_Type__c = 'SAP Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' );
        
            insert acct1;
            AccountTeamMember accTeamRec = new AccountTeamMember();
            accTeamRec.AccountId = acct1.Id;
            accTeamRec.UserId = userList[0].Id;
            accTeamRec.TeamMemberRole='BDM';
            insert accTeamRec;
            try{
                List<AccountTeamMember> accTeamMember =[SELECT Id,TeamMemberRole FROM AccountTeamMember WHERE Id  =: accTeamRec.Id LIMIT 1];  
                accteamMember[0].TeamMemberRole='ROS';
                update accTeamMember;
                accteamMember[0].TeamMemberRole='BDM';
                update accTeamMember;

                 }
                    catch(Exception e){
                    System.debug('Exception'+e);
                }
            }
            System.runAs(userList[1]){
        	Account acct2 = new Account( Name = 'A Prospect2', Account_Type__c = 'SAP Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' );
            insert acct2;
            AccountTeamMember accTeamRec2 = new AccountTeamMember();
            accTeamRec2.AccountId = acct2.Id;
            accTeamRec2.UserId = userList[1].Id;
            accTeamRec2.TeamMemberRole='BDM';
            insert accTeamRec2;
            try{
                List<AccountTeamMember> accTeamMember =[SELECT Id,TeamMemberRole FROM AccountTeamMember WHERE Id  =: accTeamRec2.Id LIMIT 1];  
                accteamMember[0].TeamMemberRole='ROS';
                update accTeamMember;
                accteamMember[0].TeamMemberRole='BDM';
                update accTeamMember;  
                 }
                    catch(Exception e){
                    System.debug('Exception'+e);
                }
            }
           //System.assertEquals(2, userList.Size());
           Test.StopTest();
    }
    @isTest
    static void accountTeamRecordDelete()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        User thisUser = new User(
            Alias               = 'saus',
            Email               = 'sales2.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User2',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = TIMEZONESIDKEY,
            Username            = USERNAME
        );
        insert thisUser;
        LstAcc[0].OwnerId=thisUser.Id;
        update LstAcc;
        AccountTeamMember accTeamRec = new AccountTeamMember();
        accTeamRec.AccountId =LstAcc[0].Id;
        accTeamRec.TeamMemberRole='BDM';
        accTeamRec.UserId=thisUser.Id;
        insert accTeamRec;
        System.runAs (thisUser) {
                 Test.StartTest();
          try{
        	  Delete accTeamRec;  
        }
        catch(Exception e){
            System.debug('Exception'+e);
        }
        //System.assertEquals(5, LstAcc.Size());
         Test.StopTest();}
     }
    @isTest
    static void roleAccountTeamRecordDelete(){
        List<User> userList = new List<User>{
            new User( Alias = 'manager', Email = 'manager.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'Manager', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    UserRoleId= [ Select Id From UserRole Where DeveloperName='Sr_Manager_West'].Id,
                    TimeZoneSidKey = 'America/Los_Angeles', Username = 'manager.test@nestle.com.ncp.invalid'),
			new User( Alias = 'srmanage', Email = 'srmanager.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'SrManager', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    UserRoleId= [ Select Id From UserRole Where DeveloperName='FS_Director_West_1'].Id,
                     TimeZoneSidKey = 'America/Los_Angeles', Username = 'srmanager.test@nestle.com.ncp.invalid')};
        insert userList;

        Test.startTest();

        System.runAs(userList[0]){
            Account acct1 = new Account( Name = 'A Prospect', Account_Type__c = 'SAP Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' );
        
            insert acct1;
            AccountTeamMember accTeamRec = new AccountTeamMember();
            accTeamRec.AccountId = acct1.Id;
            accTeamRec.UserId = userList[0].Id;
            accTeamRec.TeamMemberRole='BDM';
            insert accTeamRec;
            try{
                Delete accTeamRec;  
                 }
                    catch(Exception e){
                    System.debug('Exception'+e);
                }
            }
            System.runAs(userList[1]){
        	Account acct2 = new Account( Name = 'A Prospect2', Account_Type__c = 'SAP Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' );
            insert acct2;
            AccountTeamMember accTeamRec2 = new AccountTeamMember();
            accTeamRec2.AccountId = acct2.Id;
            accTeamRec2.UserId = userList[1].Id;
            accTeamRec2.TeamMemberRole='BDM';
            insert accTeamRec2;
            try{
                Delete accTeamRec2;  
                 }
                    catch(Exception e){
                    System.debug('Exception'+e);
                }
            }
           //System.assertEquals(2, userList.Size());
           Test.StopTest();
        }
    
    @isTest
    static void accountTeamRecordCreateTest()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<AccountTeamMember> LstAccTeam = new List<AccountTeamMember>();
        AccountTeamMember accTeamRec = new AccountTeamMember();
        accTeamRec.AccountId =LstAcc[0].Id;
        accTeamRec.TeamMemberRole='ROS';
        accTeamRec.UserId=userInfo.getUserId();
        LstAccTeam.add(accTeamRec);
        User thisUser = new User(
            Alias               = 'saus',
            Email               = 'sales3.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User3',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = TIMEZONESIDKEY,
            Username            = USERNAME
        );
        insert thisUser;
        AccountTeamMember accTeamRec1 = new AccountTeamMember();
        accTeamRec1.AccountId =LstAcc[0].Id;
        accTeamRec1.TeamMemberRole='ROS';
        accTeamRec1.UserId=thisUser.Id;
        LstAccTeam.add(accTeamRec1);
        System.runAs (thisUser) {
        Test.StartTest();
          try{
        insert LstAccTeam;
        LstAcc[0].Price_Group__c='UK';
        Update LstAcc;
        LstAccTeam[0].TeamMemberRole='BDM';
        insert LstAccTeam[0];
        }
        catch(Exception e){
            System.debug('Exception'+e);
        }
        //System.assertEquals(5, LstAcc.Size());
         Test.StopTest();}
     } 
    
     @isTest
    static void accountTeamRecordBNationalAccTest()
    {	
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Corporate_Account').getRecordTypeId();
        
            Account a = new Account(Name='Test Account',Route_To_Market__c='Direct Only', 
                                    Account_Type__c='Corporate Account',RecordTypeId = AccRTId);
       
        User thisUser = new User(
            Alias               = 'saus',
            Email               = 'sales3.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'NCP',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'Sales User3',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='NCP Sales' ].Id,
            TimeZoneSidKey      = TIMEZONESIDKEY,
            Username            = USERNAME
        );
        insert thisUser;
         
        System.runAs (thisUser) {
        AccountTeamServices_Test.insertUserToPermissionset(thisUser.Id);
        Test.StartTest();
          try{
              insert a;
        List<AccountTeamMember> LstAccTeam = new List<AccountTeamMember>();
        AccountTeamMember accTeamRec = new AccountTeamMember();
        accTeamRec.AccountId =a.Id;
        accTeamRec.TeamMemberRole='ROS';
        accTeamRec.UserId=userInfo.getUserId();
        LstAccTeam.add(accTeamRec);
        insert LstAccTeam;
        LstAccTeam[0].TeamMemberRole='NAE';
        insert LstAccTeam[0];
        LstAccTeam[0].TeamMemberRole='RM';
        Update LstAccTeam[0];
        //System.assertEquals(1, LstAccTeam.Size());
        }
        catch(Exception e){
            System.debug('Exception'+e);
        }
         Test.StopTest();}
     } 
     
     /***************** Addded on 01/07/2021 As part of the ticket NCPSL-14853(R3.1.03) ********************/
      @isTest
     static void accountTeamRecordNationalAccTest()
     {	
         Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Corporate_Account').getRecordTypeId();
         
             Account a = new Account(Name='Test Account',Route_To_Market__c='Direct Only', 
                                     Account_Type__c='Corporate Account',RecordTypeId = AccRTId);
        
         User thisUser = new User(
             Alias               = 'saus',
             Email               = 'sales3.user@nestle.com.invalid',
             EmailEncodingKey    = 'UTF-8',
             FirstName           = 'NCP',
             LanguageLocaleKey   = 'en_US',
             LastName            = 'Sales User3',
             LocaleSidKey        = 'en_US',
             ProfileId           = [ Select Id From Profile Where Name='System Administrator' ].Id,
             TimeZoneSidKey      = TIMEZONESIDKEY,
             Username            = USERNAME
         );
         insert thisUser;
         
         System.runAs (thisUser) {
         AccountTeamServices_Test.insertUserToPermissionset(thisUser.Id);
         Test.StartTest();
           try{
               insert a;
         List<AccountTeamMember> LstAccTeam = new List<AccountTeamMember>();
         AccountTeamMember accTeamRec = new AccountTeamMember();
         accTeamRec.AccountId =a.Id;
         accTeamRec.TeamMemberRole='ROS';
         accTeamRec.UserId=userInfo.getUserId();
         LstAccTeam.add(accTeamRec);
         insert LstAccTeam;
         LstAccTeam[0].TeamMemberRole='NAE';
         insert LstAccTeam[0];
         LstAccTeam[0].TeamMemberRole='RM';
         Update LstAccTeam[0];
         //System.assertEquals(1, LstAccTeam.Size());
         }
         catch(Exception e){
             System.debug('Exception'+e);
         }
          Test.StopTest();}
      } 
         
     /************************* End Of Addition ************************************************/
       
     public static void insertUserToGroup(Id userId){
            List<Group> lstGrp=[select id, developerName from Group where developerName='NCP_Users'];
            system.debug('lstGrp ='+lstGrp);
            system.debug('lstGrp id ='+lstGrp[0].id);
            GroupMember grpMem = new GroupMember();
            grpMem.UserOrGroupId = userId;
            grpMem.GroupId = lstGrp[0].Id;
            Insert grpMem;
        system.debug('end of grpMember'+grpMem);
        
	}
     public static void insertUserToPermissionset(Id userId){
            List<PermissionSetAssignment> perSet=[SELECT Id,PermissionSetId FROM PermissionSetAssignment WHERE PermissionSet.Name ='Corporate_Account_Management' LIMIT 1];
            PermissionSetAssignment perSetMem = new PermissionSetAssignment();
            perSetMem.AssigneeId = userId;
            perSetMem.PermissionSetId = perSet[0].PermissionSetId;
            Insert perSetMem;        
            
	}
    public static void insertUserToNAEGroup(Id userId){
            List<Group> lstGrp=[select id, developerName from Group where developerName='NAE_Users'];
            GroupMember grpMem = new GroupMember();
            grpMem.UserOrGroupId = userId;
            grpMem.GroupId = lstGrp[0].Id;
            Insert grpMem;
	}
}