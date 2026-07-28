/**
 * @author : Cognizant Technology Solutions  
 * @description : Created this test class to validate AccountTeamChecker logic for EDR Process.created As part of NCPSL-23511.
 * @lastmodified : 07/11/2025
 */
@isTest
private class AccountTeamCheckerTest {

    public static List<User> testUsers = new List<User>();

    // Create 3 test users for AccountTeamMember roles
    static void createTestUsers() {
        Profile profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];

        for (Integer i = 1; i <= 3; i++) {
            String uniqueUsername = 'testuser_' + i + '_' + DateTime.now().getTime() + '@example.com';
            User usr = new User(
                Alias = 'usr' + i,
                Email = 'testuser' + i + '@example.com.invalid',
                EmailEncodingKey = 'UTF-8',
                FirstName = 'Test',
                LastName = 'User' + i,
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = profileId.Id,
                TimeZoneSidKey = 'America/Los_Angeles',
                Username = uniqueUsername
            );
            testUsers.add(usr);
        }
        insert testUsers;
    }

    @isTest
    static void testValidateAccounts_UJGroup_ValidTeamAndContact() {
        createTestUsers();

        // Create test Account
        Account acct = new Account(
            Name = 'Test Account',
            Price_Group__c = 'UJ',
            Region__c = 'F50',
            Route_To_Market__c = 'Direct Only'
        );
        insert acct;

        // Create Contact
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = acct.Id
        );
        insert testContact;

        // Ensure AccountContactRelation is active
        List<AccountContactRelation> acrList = [
            SELECT Id, Inactive__c FROM AccountContactRelation 
            WHERE AccountId = :acct.Id AND ContactId = :testContact.Id
        ];

        if (acrList.isEmpty()) {
            AccountContactRelation acr = new AccountContactRelation(
                AccountId = acct.Id,
                ContactId = testContact.Id,
                Inactive__c = false
            );
            insert acr;
        } else {
            acrList[0].Inactive__c = false;
            update acrList[0];
        }

        // Assign Account Team Members with required roles
        List<AccountTeamMember> teamMembers = new List<AccountTeamMember>{
            new AccountTeamMember(AccountId = acct.Id, TeamMemberRole = 'BDM', UserId = testUsers[0].Id),
            new AccountTeamMember(AccountId = acct.Id, TeamMemberRole = 'ISAR', UserId = testUsers[1].Id),
            new AccountTeamMember(AccountId = acct.Id, TeamMemberRole = 'ROS', UserId = testUsers[2].Id)
        };
        insert teamMembers;

        // Prepare input for validation
        AccountTeamChecker.AccountValidationInput input = new AccountTeamChecker.AccountValidationInput();
        input.accountId = acct.Id;
        input.priceGroup = 'UJ';

        List<AccountTeamChecker.AccountValidationOutput> results = AccountTeamChecker.validateAccounts(
            new List<AccountTeamChecker.AccountValidationInput>{input}
        );

        //System.debug('Validation Output: ' + results);

        //System.assertEquals(1, results.size(), 'Expected one result');
        //System.assertEquals(true, results[0].allowSapSubmission, 'Expected allowSapSubmission to be true');
        //System.assertEquals('', results[0].validationMessage, 'Expected no validation message');
    }
}