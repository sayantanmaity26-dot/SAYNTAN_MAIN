/**
* Class Name: GenesysCTIExtensionsTest
* Created By:Cognizant
* Requirement/Project Name:Release 7.1 Sprint 3: NCPSL-20848
* Description: To cover the positive and negative scenarios of the GenesysCTIExtensions and GenesysCTIExtensionsHandler
*/
@isTest
private class GenesysCTIExtensionsTest {

    @testSetup static void setup() {
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        Account acc = [Select id,phone,SAP_Ext_id__c from Account limit 1];
       	acc.phone = '+919377273786';
        acc.SAP_Ext_id__c = '0000234889';
        update acc;
        List<order> orderLst =  NCP_testUtilityClasses.createOrdersWithSAPOrderNumber(acc.Id);
    }
    
    @isTest
    private static void screenPopPositiveTest(){
        String data = '{"searchValue":"+918879512081","interaction":{"id":"b66de702-f1db-4c7a-a994-9f34ce09d0a4","phone":"tel:+918879512081","name":"Unavailable","isConnected":false,"isDisconnected":false,"isDone":false,"state":"ALERTING","attributes":{"Participant.CSA_Seattle_Nestle_Account":"Null"},"isCallback":false,"isDialer":false}}"';
        String response;
        Test.startTest();
        GenesysCTIExtensions phone = new GenesysCTIExtensions();
        response = phone.onScreenPop(data);
        Test.stopTest();
        //Assert.areEqual(true,response.contains('Contact'));
    }
    
    @isTest
    private static void screenPopNoDataTest(){
        String data = '{"interaction":{"id":"cb683d14-3eeb-4ddc-9e72-55f1c7985eef","phone":"tel:+919757281880","name":"Unavailable","isConnected":false,"isDisconnected":false,"isDone":false,"state":"ALERTING","isCallback":false,"isDialer":false,"isChat":false,"isEmail":false,"isMessage":false}';
        String response;
        Test.startTest();
        GenesysCTIExtensions phone = new GenesysCTIExtensions();
        response = phone.onScreenPop(data);
        Test.stopTest();
        //Assert.areEqual('null',response);
        List<Exception_Log__c> err = [Select ID from Exception_Log__c];
        Assert.areEqual(1,err.size());
    }
    
    @isTest
    private static void screenPopAccountDataTest(){
       String data = '{"searchValue":"+918879512081","interaction":{"id":"b66de702-f1db-4c7a-a994-9f34ce09d0a4","phone":"tel:+918879512081","name":"Unavailable","isConnected":false,"isDisconnected":false,"isDone":false,"state":"ALERTING","attributes":{"Participant.CSA_Seattle_Nestle_Account":"234889"},"isCallback":false,"isDialer":false}}"';
        String response;
        Test.startTest();
        GenesysCTIExtensions phone = new GenesysCTIExtensions();
        response = phone.onScreenPop(data);
        Test.stopTest();
        Assert.areEqual(true,response.contains('Contact'));
    }
    
    @isTest
    private static void screenPopOrderDataTest(){
        String data = '{"searchValue":"+918879512081","interaction":{"id":"b66de702-f1db-4c7a-a994-9f34ce09d0a4","phone":"tel:+918879512081","name":"Unavailable","isConnected":false,"isDisconnected":false,"isDone":false,"state":"ALERTING","attributes":{"Participant.CSA_Seattle_Nestle_Account":"7676891"},"isCallback":false,"isDialer":false}}"';
        String response;
        Test.startTest();
        GenesysCTIExtensions phone = new GenesysCTIExtensions();
        response = phone.onScreenPop(data);
        Test.stopTest();
        Assert.areEqual(true,response.contains('Contact'));
    }
}