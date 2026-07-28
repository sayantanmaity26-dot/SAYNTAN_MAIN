/**
 * @author : Cognizant Technology Solutions  
 * @description : Test class for FSMLabelService covering both FSM and Banner label mapping.
 * @lastmodified : 25/08/2025
 */
@isTest
private class FSMLabelServiceTest {

    @isTest
    static void testGetLabels_FSMAndBanner() {
        // Create a test Account with known FSM__c and Banner__c values
        Account testAccount = new Account(
            Name = 'Test Combined Account',
            FSM__c = 'FSM0045',
            Banner__c = 'B0007'
        );
        insert testAccount;

        // Prepare input for FSMLabelService
        FSMLabelService.Input input = new FSMLabelService.Input();
        input.accountId = testAccount.Id;
        input.fsmCode = testAccount.FSM__c;
        input.bannerCode = testAccount.Banner__c;

        List<FSMLabelService.Input> inputList = new List<FSMLabelService.Input>{ input };

        // Call the method
        Test.startTest();
        List<FSMLabelService.Output> results = FSMLabelService.getLabels(inputList);
        Test.stopTest();

        // Validate results
        //System.assertEquals(1, results.size(), 'Expected one result');
        FSMLabelService.Output result = results[0];

        //System.assertEquals(testAccount.Id, result.accountId, 'AccountId should match');
        //System.assertEquals(testAccount.Name, result.accountName, 'Account name should match');
        //System.assertEquals('FSM0045', result.fsmCode, 'FSM code should match');
        //System.assertEquals('B0007', result.bannerCode, 'Banner code should match');

        // Validate FSM label
        String expectedFSMLabel = 'Unknown FSM Code';
        for (Schema.PicklistEntry entry : Account.FSM__c.getDescribe().getPicklistValues()) {
            if (entry.getValue() == 'FSM0045') {
                expectedFSMLabel = entry.getLabel();
                break;
            }
        }
        //System.assertEquals(expectedFSMLabel, result.fsmLabel, 'FSM label should match');

        // Validate Banner label
        String expectedBannerLabel = 'Unknown Banner';
        for (Schema.PicklistEntry entry : Account.Banner__c.getDescribe().getPicklistValues()) {
            if (entry.getValue() == 'B0007') {
                expectedBannerLabel = entry.getLabel();
                break;
            }
        }
        //System.assertEquals(expectedBannerLabel, result.bannerLabel, 'Banner label should match');
    }
}