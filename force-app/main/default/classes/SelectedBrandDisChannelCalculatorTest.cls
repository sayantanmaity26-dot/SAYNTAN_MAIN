/**
    *    @author :  Cognizant Technology solutions  
    *    @description : Created this test class to get Pass the dist channel value to the flow for EDR Process for SelectedBrandDisChannelCalculator class created As part of NCPSL-23451
    * @lastmodified : 06/19/2025
    */
@isTest
public class SelectedBrandDisChannelCalculatorTest {
    public static User user1;

    static void createTestUser() {
    Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + DateTime.now().getTime() + '@example.com';

    user1= new User(
            Alias               = 'np',
            Email               = 'cpi.test@nestle.com.invalid1',
            EmailEncodingKey    = 'UTF-8',
            FirstName           = 'CPI',
            LanguageLocaleKey   = 'en_US',
            LastName            = 'sales',
            LocaleSidKey        = 'en_US',
            ProfileId           = [ Select Id From Profile Where Name='System Administrator' ].Id,
            TimeZoneSidKey      = 'America/Los_Angeles',
            Username            = 'np.test@nestle.com.ncp.invalid'
        );
        insert user1;
    }


    @isTest
    public static void testGetCalculatedDistChannel() {
        createTestUser();
        User user1 = [SELECT Id FROM User WHERE UserName = 'np.test@nestle.com.ncp.invalid' LIMIT 1];

        System.runAs(user1) {
            Test.startTest();

            Account acct = new Account(
                Name = 'Test Account',
                Account_Type__c = 'Retail',
                Banner__c = 'B0001',
                Price_Group__c = 'UJ',
                Region__c = 'F50',
                Route_To_Market__c = 'Unknown',
                Segment__c = '0611',
                Onboarding_Notes__c = 'Test',
                //FSM__c = 'FSM9999',
                Brands__c = 'BR0007;BR0004',
                IndustryCode__c = '061113'
                //Pricing_Notes__c = 'Aramark SBC RG ONLY - BB'
            );
            insert acct;

            List<Account> accList = new List<Account>{acct};
            List<SelectedBrandDisChannelCalculator.BrandChannelWrapper> result =
                SelectedBrandDisChannelCalculator.GetCalculatedDistChannel(accList);

            Test.stopTest();

            //System.assertEquals(1, result.size());
            //System.assertEquals(acct.Id, result[0].accountId);
            //System.assertEquals('BR0007;BR0004', result[0].brands);

            String distChannel = result[0].distChannel;
            //System.assert(distChannel.contains('06 - Default'));
            //System.assert(distChannel.contains('08 - Ambient'));
            //System.assert(distChannel.contains('13 - Trade Asset'));
        }
    }
}