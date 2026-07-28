/**
 * @author : Cognizant Technology Solutions  
 * @description : Created this class to check the Account team of the record to the flow for EDR Process created As part of NCPSL-23511
 * @lastmodified : 7/11/2025
 */
public class AccountTeamChecker {

    public class AccountValidationInput {
        @InvocableVariable(required=true)
        public Id accountId;

        @InvocableVariable
        public String priceGroup;
    }

    public class AccountValidationOutput {
        @InvocableVariable
        public Id accountId;

        @InvocableVariable
        public Boolean allowSapSubmission;

        @InvocableVariable
        public String validationMessage;
    }

    @InvocableMethod(label='Validate Account Team and Related Contact')
    public static List<AccountValidationOutput> validateAccounts(List<AccountValidationInput> inputs) {
        Set<Id> accountIds = new Set<Id>();
        Map<Id, String> priceGroupMap = new Map<Id, String>();

        for (AccountValidationInput input : inputs) {
            accountIds.add(input.accountId);
            priceGroupMap.put(input.accountId, input.priceGroup);
        }

        // Fetch Account Team roles
        Map<Id, Set<String>> teamRolesMap = new Map<Id, Set<String>>();
        for (AccountTeamMember member : [
            SELECT AccountId, TeamMemberRole FROM AccountTeamMember WHERE AccountId IN :accountIds
        ]) {
            if (!teamRolesMap.containsKey(member.AccountId)) {
                teamRolesMap.put(member.AccountId, new Set<String>());
            }
            teamRolesMap.get(member.AccountId).add(member.TeamMemberRole);
        }

        // Fetch active Related Contacts
        Set<Id> accountsWithActiveContacts = new Set<Id>();
        for (AccountContactRelation acr : [
            SELECT AccountId FROM AccountContactRelation 
            WHERE AccountId IN :accountIds AND Inactive__c = false
        ]) {
            accountsWithActiveContacts.add(acr.AccountId);
        }

        List<AccountValidationOutput> results = new List<AccountValidationOutput>();

        for (Id accId : accountIds) {
            String priceGroup = priceGroupMap.get(accId);
            Set<String> roles = teamRolesMap.containsKey(accId) ? teamRolesMap.get(accId) : new Set<String>();
            Boolean hasActiveContact = accountsWithActiveContacts.contains(accId);

            Boolean contactValid = hasActiveContact;
            Boolean teamValid = false;

            List<String> orderedMessages = new List<String>();

            // Validate team roles based on Price Group
            if (priceGroup == 'UJ') {
                teamValid = roles.contains('BDM') && roles.contains('ISAR') && roles.contains('ROS');
                if (!teamValid) {
                    orderedMessages.add('- ' + Label.EDRFoodservice);
                    //System.debug('Team role validation failed for UJ group on Account: ' + accId);
                }
            } else if (priceGroup == 'UK') {
                teamValid = roles.contains('BDM') && (roles.contains('ROS') || roles.contains('NAE'));
                if (!teamValid) {
                    orderedMessages.add('- ' + Label.EDRWorkplaceMarketplace);
                    //System.debug('Team role validation failed for UK group on Account: ' + accId);
                }
            } else {
                teamValid = true;
                //System.debug('No team role validation required for Price Group: ' + priceGroup);
            }

            // Validate Related Contact
            if (!contactValid) {
                orderedMessages.add('- ' + Label.EDRRelatedContact);
                //System.debug('Contact validation failed for Account: ' + accId);
            }
            Boolean allowSapSubmission = contactValid && teamValid;
            AccountValidationOutput output = new AccountValidationOutput();
            output.accountId = accId;
            output.allowSapSubmission = allowSapSubmission;
            output.validationMessage = String.join(orderedMessages, '\n');

            results.add(output);
        }
        return results;
    }
}