/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Feb 2, 2026
* Release		  : Release 9.2 NCPSL-24413
* Class Name      : IntegrationKillSwitch
* Summary         : This class is used to check the Integration_Event_Control__mdt 
					Which is This is a guardrail because orgs can hit Platform Event publish/delivery allocations 
					under heavy update volumes
****************************************************************/
public with sharing class IntegrationKillSwitch {
    @TestVisible
    private static Boolean testOverrideDisabled;

    public class Output {
        @InvocableVariable
        public Boolean isDisabled;
    }

    @InvocableMethod(label='Check Generic Kill Switch')
    public static List<Output> check(List<String> input) {
        Output out = new Output();

        if (testOverrideDisabled != null) {
            out.isDisabled = testOverrideDisabled;
            return new List<Output>{ out };
        }

        Integration_Event_Control__mdt ctrl =
            Integration_Event_Control__mdt.getInstance('Default');

        out.isDisabled = (ctrl != null && ctrl.Disable_All_Events__c);
        return new List<Output>{ out };
    }
}