/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : March 25th, 2023
* Class Name      : AccountDuplicateCalloutTESt
* Summary         : Test Class to cover AccountDuplicateCallout class
********************************************************************************************************************************************************/            
/*
* Revision History : March 25th, 2023 Cognizant Technology Solutions IT Team (created)
 
*/
@isTest
public class AccountOnboardingTrackerTest{
   
    @TestSetUp
    public static void testdataForAccount(){
       
        Account newAccount = new Account();
        newAccount.Name = 'Dollar General 10808';
        
        newAccount.ShippingStreet = 'Earhart Blvd';
        newAccount.ShippingCity = 'New Orleans';
        newAccount.ShippingState = 'Louisiana';
        newAccount.ShippingPostalCode = '70118';
        newAccount.ShippingCountryCode = 'US';
        neWAccount.Logistic_Status__c='';
        neWAccount.Logistic_Date__c=System.now();
        newAccount.Logistic_Comment__c='';
        newAccount.Credit_Comment__c='';
        newAccount.Credit_Status__c='';
        newAccount.Credit_Date__c=System.now();
        //newAccount.MD_Setup_Comment__c='';
        newAccount.MD_Setup_Status__c='';
        newAccount.MD_Setup_Date__c=System.now();
        newAccount.SAP_ID_Created_Status__c='';
        newAccount.SAP_ID_Created_Date__c=System.now();
        newAccount.PB_Assignment_Status__c='';
        newAccount.Atl_CL6_Assignment_Status__c='';
        newAccount.Atl_CL6_Assignment_Date__c= System.now();
        
       
     
        insert newAccount;
       
       
    }
    @isTest
    public static void testAccountCallout(){
       Test.startTest();
        Account acc = [Select id,Name From Account Limit 1];
        Test.setMock(HttpCalloutMock.class, new AccountOnboardingTrackerMockResponse());
        try{
          AccountOnboardingTrackerCallout.updateAccountRec(acc.id);  
        }catch(Exception e){
          
        }
        
       
        //System.assertNotEquals(AccountDuplicateCallout.wrapperList , null);
       
     
 
        Test.stopTest();
    }
}