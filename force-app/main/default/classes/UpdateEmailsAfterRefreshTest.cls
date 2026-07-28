@IsTest(seeAllData=false)
public class UpdateEmailsAfterRefreshTest {

    @TestSetup
    static void setup(){
        
        Contact con = new Contact();
        con.FirstName = 'TestCon';
        con.LastName = 'TestEmail';
        con.Email = 'testcon@nestle.com.ncp.invalid';
            
        insert con;
    }

    @isTest
    static void UpdateEmailsAfterRefreshTest() {

        String orgAbbreviation = '.' + UserInfo.getUserName().substringAfterLast('.');
        Boolean runningInASandbox = false;
        runningInASandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;

        Test.startTest();
        UpdateEmailsAfterRefresh updateEmails = new UpdateEmailsAfterRefresh();
        Id batchProcessId = Database.executeBatch(updateEmails);
        Test.stopTest();
        Contact con = [SELECT Id, Email FROM Contact WHERE LastName = 'TestEmail' LIMIT 1];
        if(runningInASandbox){
            system.assertNotEquals('testcon@nestle.com.ncp.invalid', con.Email);
        	system.assertEquals('testcon@nestle.com.ncp.invalid' + orgAbbreviation, con.Email);
        }else
            system.assertEquals('testcon@nestle.com.ncp.invalid', con.Email);
        
    }
}
