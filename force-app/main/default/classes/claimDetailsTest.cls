@isTest
public class claimDetailsTest {
    @TestSetUp
    public static void testdataForAccount(){
        
        //Create Account testData
        Account newAccount = new Account();
        newAccount.Name = 'Dollar General 10808';
        insert newAccount;
        
        //Create Order testData
        Order newOrder = new Order();
        newOrder.Order_Date_Time__c=System.now();
        newOrder.AccountId=newAccount.Id;
        newOrder.Status='ORIV';
        newOrder.EffectiveDate=System.Today();
        insert newOrder;
       
    }
    @isTest
    public static void testAccountCallout(){
       Test.startTest();
        Order ord = [Select id,Name From Order];
        Test.setMock(HttpCalloutMock.class, new claimsDetailsMockResponse());
        claimDetailsController.getClaimsData(ord.id);
       Test.stopTest();
    }
}