/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : March 25th, 2023
* Class Name      : AccountDuplicateCalloutMockResponse
* Summary         : Test Class to cover AccountDuplicateCallout class
********************************************************************************************************************************************************/            
/*
* Revision History : March 25th, 2023 Cognizant Technology Solutions IT Team (created)
 
*/
@isTest
public class AccountDuplicatorCalloutTest {
   
    @TestSetUp
    public static void testdataForAccount(){
       
        Account newAccount = new Account();
        newAccount.Name = 'Dollar General 10808';
        
        newAccount.ShippingStreet = 'Earhart Blvd';
        newAccount.ShippingCity = 'New Orleans';
        newAccount.ShippingState = 'Louisiana';
        newAccount.ShippingPostalCode = '70118';
        newAccount.ShippingCountryCode = 'US';
       
     
        insert newAccount;
       
       
    }
    @isTest
    public static void testAccountCallout(){
       Test.startTest();
        Account acc = [Select id,Name From Account Limit 1];
        Test.setMock(HttpCalloutMock.class, new AccountDuplicateCalloutMockResponse());
        AccountDuplicateCallout.generateRequestBody(acc.id);
       
        System.assertNotEquals(AccountDuplicateCallout.wrapperList , null);
       
     
 
        Test.stopTest();
    }
}