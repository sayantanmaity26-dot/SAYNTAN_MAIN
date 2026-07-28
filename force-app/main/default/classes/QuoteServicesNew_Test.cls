/*
 @Author:-Khaleelur Rahman
 @Date Created :- 9th March,2020
 @Description :- Test Class to cover QuoteServices
*/
@isTest(seeAllData=false)
public class QuoteServicesNew_Test {
   // creating the test data to test the QuoteService Class
    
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
    
    @isTest
    static void testSetQuoteToOrder(){  
        User usr1 = new User(
            Alias               = 'saus',
            Email               = 'sales.user@nestle.com.invalid',
            EmailEncodingKey    = 'UTF-8',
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

        System.runAs (thisUser) {
			usr1.UserRoleId = [Select Id,Name from Userrole Where Name='FS Sales VP'].id;
            update usr1;
        	QuoteServicesNew_Test.insertUserToGroup(usr1.Id);
        }
           
       
        Id standardPB2=Test.getStandardPricebookId();
        Pricebook2 standardPricebook2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        //List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        Account a = new Account(Name='Test Account',  DBA_Name__c='Tester', 
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    Route_To_Market__c='Direct Only',
                                    Banner__c='B0001',SAP_Ext_ID__c='1234',BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account',RecordTypeId = AccRTId);
            insert a;
        a.SAP_Ext_ID__c='45091842';
        a.Pricebook_FinishedGoods__c=standardPB2;
        update a; 
       
        List<Opportunity> op=NCP_testUtilityClasses.createOpportunities(a.Id,a.Pricebook_FinishedGoods__c);
        
        List<Quote> quo= NCP_testUtilityClasses.createQuotes(op[0].id,a.id);
       
        quo[0].Status='Presented';
        update quo[0];
        
         Test.StartTest();
        System.runAs (usr1){
            
            try{
                
                 delete quo[0];  
                
            }
            Catch(Exception e){
                system.debug('exception :'+e);// validation rule is fired here
            }
         
        }
        Test.StopTest();
    }
    
}