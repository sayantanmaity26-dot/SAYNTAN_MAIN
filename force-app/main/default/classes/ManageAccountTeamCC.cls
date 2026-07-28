/**
 *  @name           ManageAccountTeamCC
 *  @author         Accenture
 *  @description    Custom controller for 'manageAcountTeamLwc' component.
 *  @dependent      manageAccountTeamLwc
 *  Class modified for Requirement: NCPSL-13723
 */
public without sharing class ManageAccountTeamCC {

    /**
     *  Checks current user for account team management access.
     *  @name           setupManager
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @param          acctId  Account ID
     *  @return         ManageWrapper - if user has manage access, true wrapped with
     *                    list of team members, false wrapped with null list otherwise
     *  @since          1.0.04
     *  @version        2.2.02
     */
    @AuraEnabled(cacheable=true)
    public static ManageWrapper setupManager(Id acctId) {
        acctId = Id.valueOf( String.escapeSingleQuotes(acctId) );
        if ( acctId.getSobjectType() == Account.SObjectType ) {
            /* get information to know if current user can manage account team */
            Map<Id , Profile> profileInfo = new Map<Id, Profile>(
                [ SELECT Id ,Name
                    FROM Profile
                   WHERE Name = 'NCP ISAR'or Name = 'System Administrator' ]
            );
            /* Added Manager and Sr. Manager role check for NCPSL-13723 variables added are profileInfo2, roleInfo, NAEUserRoleCheck and SAPAccountRoleCheck*/
            Map<Id , UserRole> roleInfo = new Map<Id, UserRole>(
                [SELECT Id, UserRole.Name 
                 FROM UserRole
                 // NCPSL-21769 fix
                 WHERE UserRole.Name LIKE '%Director%' OR UserRole.Name LIKE 'Sr. Manager%'
                ]
            );
            Map<Id, Profile> profileInfo2 = new Map<Id, Profile>(
                [ SELECT Id ,Name
                    FROM Profile
                   WHERE Name = 'NCP Sales'or Name = 'System Administrator' ]
            );

            Map<Id, Account> AccountDetail = new Map<Id, Account>(
                [ SELECT Id ,Account_Type__c, RecordType.Name
                    FROM Account
                   WHERE Id =: Id.valueOf(String.escapeSingleQuotes(acctId)) ]
            );
            List<String> AccountType = new List<String>();
            AccountType.Add('Prospect Account');
            AccountType.Add('Under ISAR Review');
            AccountType.Add('Regional Account');
            //NCPSL-23107 Bug fix by adding Non-SAP Account Type Check
            accountType.Add('Non-SAP Account');
           
            Integer UserCount =[SELECT Count() FROM PermissionSetAssignment WHERE Assignee.Name =: userInfo.getName() AND PermissionSet.Name ='Corporate_Account_Management' LIMIT 1];
            String accType =   AccountDetail.get( acctId ).Account_Type__c ;
            /* Below 5 variable decides whether user can click on Manage Team Member Button and insert Account team record.*/
            Boolean NAEUserCheck =(profileInfo.containsKey(Userinfo.getProfileId()) ? profileInfo.get(Userinfo.getProfileId()).Name == 'System Administrator' || UserCount >0 :UserCount >0 ) && (accType).equalsIgnoreCase('Corporate Account');
            Boolean SAPAccountCheck =profileInfo.containsKey(Userinfo.getProfileId()) && ((accType).equalsIgnoreCase('Onboarding in Process') || (accType).equalsIgnoreCase('SAP Account'));
            Boolean ProspectAndRegionalAccCheck =AccountType.Contains(accType);
            Boolean NAEUserRoleCheck =(profileInfo2.containsKey(Userinfo.getProfileId()) && roleInfo.containsKey(Userinfo.getUserRoleId()) ? profileInfo2.get(Userinfo.getProfileId()).Name == 'System Administrator' || UserCount >0 :UserCount >0 ) && (accType).equalsIgnoreCase('Corporate Account');
            Boolean SAPAccountRoleCheck = roleInfo.containsKey(Userinfo.getUserRoleId()) && ((accType).equalsIgnoreCase('Onboarding in Process') || (accType).equalsIgnoreCase('SAP Account'));
                        
            if (SAPAccountCheck || ProspectAndRegionalAccCheck || NAEUserCheck || SAPAccountRoleCheck || NAEUserRoleCheck) {
                return new ManageWrapper( true, [ SELECT Id, toLabel(TeamMemberRole), UserId, User.Name
                                                    FROM AccountTeamMember
                                                   WHERE AccountId = :Id.valueOf( String.escapeSingleQuotes(acctId) )
                                                ORDER BY User.LastName ],null );
            } 
            
            else{
                if((accType).equalsIgnoreCase('Corporate Account'))
                {
                  return new ManageWrapper( false, null, 'Only CAMs and those above them in the hierarchy may edit Account Teams on National Accounts.' );  
                }
                return new ManageWrapper( false, null, 'To manage, you must be the account ISAR, a Sr. Manager, a Director or an admin.' );
            }
            
        } else {
            System.debug( '--> ERROR: ManageAccountTeamCC.setupManager() .. passed ' +
                    'value, "' + String.escapeSingleQuotes(acctId) + '," is not an account Id' );
        }
        return null;
    }


    /**
     *  @name           deleteAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Helper class to bypass sharing rules when looking to delete
     *                    team member.
     *  @param          String memberId - AccountTeamMember record Id to delete
     *  @return         String - error message if error, null if success
     */
    @AuraEnabled
    public static String deleteAtm(String memberId) {
        Database.DeleteResult dr = Database.delete( Id.valueOf( String.escapeSingleQuotes(memberId) ), false );
        if ( dr.isSuccess() ) {
            return null;
        } else {
            List<Database.Error> errList = dr.getErrors();
            return ( (errList != null) && !errList.isEmpty() ) ? errList[0].getMessage() : '';
        }
    }


    /**
     *  @name           insertAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Helper class to bypass sharing rules when looking to create
     *                    team member.
     *  @param          String acctId - parent AccountId
     *                  String memberRole - new TeamMemberRole value
     *                  String userId - new UserId value
     *  @return         String - error message if error, null if success
     */
    @AuraEnabled
    public static String insertAtm(String acctId, String memberRole, String userId) {
        Database.SaveResult sr = Database.insert( new AccountTeamMember(
            AccountId = Id.valueOf( String.escapeSingleQuotes(acctId) ),
            TeamMemberRole = memberRole,
            UserId = Id.valueOf( String.escapeSingleQuotes(userId) )
        ), false );
        if ( sr.isSuccess() ) {
            return null;
        } else {
            List<Database.Error> errList = sr.getErrors();
            return ( (errList != null) && !errList.isEmpty() ) ? errList[0].getMessage() : '';
        }
    }


    /**
     *  @name           updateAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Helper class to bypass sharing rules when looking to update
     *                    team member.
     *  @param          String memberId - AccountTeamMember record Id to delete
     *                  String memberRole - updated TeamMemberRole value
     *                  String userId - updated UserId value
     *  @return         String - error message if error, null if success
     */
    @AuraEnabled
    public static String updateAtm(String memberId, String memberRole, String userId) {
        Database.SaveResult sr = Database.update( new AccountTeamMember(
            Id = Id.valueOf( String.escapeSingleQuotes(memberId) ),
            TeamMemberRole = memberRole,
            UserId = Id.valueOf( String.escapeSingleQuotes(userId) )
        ), false );
        if ( sr.isSuccess() ) {
            return null;
        } else {
            List<Database.Error> errList = sr.getErrors();
            return ( (errList != null) && !errList.isEmpty() ) ? errList[0].getMessage() : '';
        }
    }


    /**
     *  @name           ManageWrapper
     *  @description    Helper class to wrap ability to manage team with list of members
     */
    @TestVisible
    private class ManageWrapper {
        @AuraEnabled    public Boolean manageable;
        @AuraEnabled    public List<AccountTeamMember> acctTeam;
        @AuraEnabled    public String errorMessage;

        public ManageWrapper(Boolean manageable, List<AccountTeamMember> acctTeam , String errorMessage) {
            this.manageable = manageable;
            this.acctTeam = acctTeam;
            this.errorMessage=errorMessage;
        }
    }

}