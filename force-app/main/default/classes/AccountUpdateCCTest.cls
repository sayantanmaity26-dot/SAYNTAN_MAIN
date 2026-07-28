/** Test class for 'AccountUpdateCC'
*  @name       TerritoryPlanningBatchTest
*  @author     Cognizant
*  @version    5.2
*/
@IsTest(seeAllData=false)
private class AccountUpdateCCTest {
    
    /** Sets up test data for class
*  @name   setup
*/
    @testSetup
    static void setup() {
        List<Account> accList = new List<Account>();
        List<AccountTeamMember> accTeamList = new List<AccountTeamMember>();
        Profile p = [SELECT Id FROM Profile where Name ='NCP Sales' LIMIT 1]; 
        List<user> userList = [SELECT username,id,isactive from user where isactive=true and profileid =: p.Id LIMIT 3];
        User user1,user2,user3;
        Integer count = 0; 
        for (User items : userList){
            if(count == 0){
                user1 = items;
                count=count+1;
            }else if(count == 1){
                user2 = items;
                count=count+1;
            }
            else{
                user3 =items;
            } 
        }
        Account a1 = new Account(Name= 'Account data One',ownerid =user1.id,New_Lead_Owner__c =user1.Id);
        accList.add(a1);
        Account a2 = new Account(Name= 'Account data Two',ownerid =user1.id,New_Lead_Owner__c =user1.Id);
        accList.add(a2);
        Account a3 = new Account(Name= 'Account data Three',ownerid =user2.id,New_Lead_Owner__c =user1.Id);
        accList.add(a3);
        Account a4 = new Account(Name= 'Account data four',ownerid =user2.id,New_Lead_Owner__c =user1.Id);
        accList.add(a4);
        insert accList;
        
        for (Account accvar:[SELECT id,name from Account where Name LIKE '%Account data%']){
            if(accvar.Name == 'Account data Two'){
                accTeamList.add(new AccountTeamMember(Accountid = accvar.id,TeamMemberRole = 'BDM',userid = user2.Id)); 
                accTeamList.add(new AccountTeamMember(Accountid = accvar.id,TeamMemberRole = 'ROS',userid = user3.Id));
            }else if (accvar.Name == 'Account data four'){
                accTeamList.add(new AccountTeamMember(Accountid = accvar.id,TeamMemberRole = 'BDM',userid = user2.Id)); 
                accTeamList.add(new AccountTeamMember(Accountid = accvar.id,TeamMemberRole = 'ROS',userid = user3.Id));
            }
        }
        
        insert accTeamList;
        
    }
    
    /** isTest  for class
*  @name   isTest
*/
    @isTest
    static void getAccountsTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='system administrator' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            Integer r =AccountUpdateCC.getAccounts();
            Test.stopTest();
            System.assertEquals(2,r); //,[SELECT Count() from Account where New_Lead_Owner__c !=null ]);
        }
    }
    
       /** isTest  for class
*  @name   isTest
*/
     @isTest
    static void callingBatchclassTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='system administrator' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            Id r =AccountUpdateCC.callingBatchclass();
            Test.stopTest();
            System.assertEquals(4,[SELECT Count() from AccountTeamMember where TeamMemberRole = 'BDM']);
            System.assertEquals(2,[SELECT Count() from AccountTeamMember where TeamMemberRole = 'ROS']);
            System.assertEquals(0,[SELECT Count() from Account where New_Lead_Owner__c !=null ]);
        }
    }
       /** isTest  for class
*  @name   isTest
*/
     @isTest
    static void resetAccountAlingmentPublishTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='system administrator' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            Id r =AccountUpdateCC.resetAccountAlingmentPublish();
            Test.stopTest();
            System.assertEquals(0,[SELECT Count() from Account where New_Lead_Owner__c !=null ]);
        }
    }
    
}