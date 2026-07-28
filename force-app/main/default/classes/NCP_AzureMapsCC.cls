/**
 *  Custom controller for Azure maps display.
 *  @name       NCP_AzureMapsCC
 *  @author     Accenture
 *  @since      3.0
 *  @version    3.0
 */
global with sharing class NCP_AzureMapsCC {

    /**
     *  Retrieves account and related opportunity records needed to be shown in a map.
     *  @name       getMarkers
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @return     List<Account> with the user's account teams' accounts and
     *                related, open opportunities if the user is not a VP or Director,
     *                all accounts and open opportunities otherwise
     *  @since      3.0
     *  @version    3.0
     */
    @ReadOnly
    webservice static List<Account> getMarkers() {
        Boolean isVpDir = new Map<Id, UserRole>(
            [ SELECT Id, DeveloperName
                FROM UserRole
               WHERE DeveloperName in :String.escapeSingleQuotes(System.Label.Roles_Director_VP).split(',') ]
        ).keySet().contains( UserInfo.getUserRoleId() );

        // store variables for values in 'Where' clause
        Id userId = UserInfo.getUserId();
        Integer nan = null;
        Set<String> openStages = new Set<String>{ 'Propose', 'Target', 'Won-Pending', 'Develop', 'Qualify' };
        Set<Id> custRecTypes = new Set<Id>{
            Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect').getRecordTypeId(),
            Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId()
        };
            Set<Id> custRecTypesOpp = new Set<Id>{
            Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('NCP_Corporate_Opportunity').getRecordTypeId(),
            Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('NCP_Standard_Opportunity').getRecordTypeId()
        };

        String mapQuery = 'Select Id, Name, OwnerId, Owner.Name, ShippingLatitude, ShippingLongitude,NCP_Account_Status__c, ' +
                                 'Account_Type__c, Customer_Tier__c, Open_Date__c, SAP_Ext_ID__c, ' +
                                 '(Select Id, CloseDate, OwnerId, Owner.Name, Name, StageName, ' +
                                         'Amount__c, Pending_Installation_Date__c, Pending_Training_Date__c ' +
                                    'From Opportunities ' +
                                   'Where RecordTypeId in :custRecTypesOpp and StageName in :openStages) ' +
                            'From Account ' +
                           'Where RecordTypeId in :custRecTypes ' +
                                 'and ShippingLatitude <> :nan ' +
                                 'and ShippingLongitude <> :nan' +
                   ( !isVpDir ? ' and Id in (Select AccountId ' +
                                              'From AccountTeamMember ' +
                                             'Where UserId = :userId)' : '' );
        System.debug( '--> NCP_AzureMapsCC.getMarkers() .. mapQuery = ' + mapQuery );

        return Database.query( String.escapeSingleQuotes(mapQuery) );
    }

}