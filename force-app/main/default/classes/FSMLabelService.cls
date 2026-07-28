/**
 * @author : Cognizant Technology Solutions  
 * @description : Created this class to change the fsm api to label name and pass it to the screen flow for EDR Process created As part of NCPSL-23511 And  Class to retrieve Banner picklist label and Account Name for Email.for EDR Process created As part of NCPSL-23570.
 * @lastmodified : 8/26/2025
 */
public class FSMLabelService {

    public class Input {
        @InvocableVariable(required=true)
        public Id accountId;

        @InvocableVariable
        public String fsmCode;

        @InvocableVariable
        public String bannerCode;
    }

    public class Output {
        @InvocableVariable
        public Id accountId;

        @InvocableVariable
        public String fsmCode;

        @InvocableVariable
        public String fsmLabel;

        @InvocableVariable
        public String SF_12_Ext_Id;

        @InvocableVariable
        public String bannerCode;

        @InvocableVariable
        public String bannerLabel;

        @InvocableVariable
        public String accountName;
    }

    @InvocableMethod(label='Get FSM/Banner Labels and Account Info')
    public static List<Output> getLabels(List<Input> inputs) {
        // FSM Picklist Map
        Map<String, String> fsmMap = new Map<String, String>();
        for (Schema.PicklistEntry entry : Account.FSM__c.getDescribe().getPicklistValues()) {
            fsmMap.put(entry.getValue(), entry.getLabel());
        }

        // Banner Picklist Map
        Map<String, String> bannerMap = new Map<String, String>();
        for (Schema.PicklistEntry entry : Account.Banner__c.getDescribe().getPicklistValues()) {
            bannerMap.put(entry.getValue(), entry.getLabel());
        }

        List<Output> results = new List<Output>();
        for (Input input : inputs) {
            Account acct = [SELECT Name, SF_12_Ext_Id__c FROM Account WHERE Id = :input.accountId LIMIT 1];

            Output output = new Output();
            output.accountId = input.accountId;

            // FSM logic
            if (input.fsmCode != null) {
                output.fsmCode = input.fsmCode;
                output.fsmLabel = fsmMap.containsKey(input.fsmCode) ? fsmMap.get(input.fsmCode) : 'Unknown FSM Code';
                output.SF_12_Ext_Id = acct.SF_12_Ext_Id__c;
            }

            // Banner logic
            if (input.bannerCode != null) {
                output.bannerCode = input.bannerCode;
                output.bannerLabel = bannerMap.containsKey(input.bannerCode) ? bannerMap.get(input.bannerCode) : 'Unknown Banner';
                output.accountName = acct.Name;
            }

            results.add(output);
        }

        return results;
    }
}