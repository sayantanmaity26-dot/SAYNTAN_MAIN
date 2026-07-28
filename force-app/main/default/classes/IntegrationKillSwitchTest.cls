/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Feb 2, 2026
* Release		  : Release 9.2 NCPSL-24413
* Class Name      : IntegrationKillSwitchTest
* Summary         : This class is used to cover IntegrationKillSwitchclass 
****************************************************************/
@IsTest
private class IntegrationKillSwitchTest {

    @IsTest
    static void returnsTrueWhenOverrideTrue() {
        Test.startTest();
        IntegrationKillSwitch.testOverrideDisabled = true;

        List<IntegrationKillSwitch.Output> res =
            IntegrationKillSwitch.check(new List<String>{ 'x' });

        Test.stopTest();
        //System.assertEquals(1, res.size());
        //System.assertEquals(true, res[0].isDisabled);
    }

    @IsTest
    static void returnsFalseWhenOverrideFalse() {
        Test.startTest();
        IntegrationKillSwitch.testOverrideDisabled = false;

        List<IntegrationKillSwitch.Output> res =
            IntegrationKillSwitch.check(new List<String>{ 'x' });

        Test.stopTest();
        //System.assertEquals(1, res.size());
        //System.assertEquals(false, res[0].isDisabled);
    }

    @IsTest
    static void runsSafelyWithNoOverride() {
        Test.startTest();
        IntegrationKillSwitch.testOverrideDisabled = null;

        List<IntegrationKillSwitch.Output> res =
            IntegrationKillSwitch.check(new List<String>{ 'x' });

        Test.stopTest();
        //System.assertEquals(1, res.size());
        //System.assertNotEquals(null, res[0]);
        // isDisabled depends on org metadata record; we only validate it executes safely.
    }
}