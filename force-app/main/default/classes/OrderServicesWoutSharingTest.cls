/*
 * @Author: 		Cognizant
 * @Date Created: 	20/09/2021
 * @Description:	This is a Test Class written to increase the Test coverage of the OrderServicesWoutSharing Class.
 * @Last Modified   24/09/2021 for NCPSL-15179 
 */
@IsTest public class OrderServicesWoutSharingTest {
    
    @testSetup static void setup() {
        Profile p = [SELECT Id,Name FROM Profile WHERE Name = 'System Administrator'];
        String uniqueUserName = 'administrator' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(Alias = 'standt', Email='administratoruser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          UserName=uniqueUserName);
        insert u;
        
        System.runAs(u){
              Account a = new Account(Name='Test Account1',  DBA_Name__c='Tester1',
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    Route_To_Market__c='Direct Only',
                                    Banner__c='B0001',SAP_Ext_ID__c='1234',BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account');
            
            Account b = new Account(Name='Test Account2',  DBA_Name__c='Tester2',
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    Route_To_Market__c='Direct Only',
                                    Banner__c='B0001',SAP_Ext_ID__c='1235',BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account');
            
            insert a;
            insert b;
            
            List<Order> lstord = new List<Order>();
            lstord.add(new Order(Status = 'Draft',AccountId = a.Id, EffectiveDate = System.today()));
            lstord.add(new Order(Status = 'Submitted',AccountId = b.Id, EffectiveDate = System.today()));
            insert lstord;
        }   
        
    }
    
     static testMethod void deleteDraftOrdersTest(){
         List<Order> lst = [SELECT Id from Order WHERE Status =: 'Draft'];
         String oldOrd = lst[0].Id;
         Test.startTest();
         OrderServicesWoutSharing.deleteDraftOrders(oldOrd);
         System.assertEquals(1, lst.size());
         Test.stopTest();
        }
    static testMethod void deleteDraftOrdersTest1(){
        List<Order> lst1 = [SELECT Id from Order WHERE Status =: 'Submitted'];
        String oldOrd1 = lst1[0].Id;
        Test.startTest();
        OrderServicesWoutSharing.deleteDraftOrders(oldOrd1);
        System.assertEquals(1, lst1.size());
        Test.stopTest();

    }
}