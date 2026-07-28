/**
 *  Test class for 'NCP_AzureMapsCC.'
 *  @name       NCP_AzureMapsCC_Test
 *  @author     Accenture
 *  @since      3.0
 *  @version    3.0
 */
@isTest
public class NCP_AzureMapsCC_Test {

    // 'NUM_ACCT_TEAMS' must be less than 'NUM_ACCTS,' otherwise NullPointerExceptions will occur
    private static final Integer NUM_ACCTS = 25;
    private static final Integer NUM_ACCT_TEAMS = 10;
    private static Map<String, SObject> data;

    /* START TEST SETUP ----------------------------------------------------- */

    /**
     *  Creates test users.
     *  @name       createUsers
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @since      3.0
     *  @version    3.0
     */
    @testSetup
    private static void createUsers() {
        List<UserRole> vpDirs = [ SELECT Id, DeveloperName
                                    FROM UserRole
                                   WHERE DeveloperName in :String.escapeSingleQuotes(System.Label.Roles_Director_VP).split(',')
                                   LIMIT 1 ];
        List<Profile> sales = [ SELECT Id, Name
                                  FROM Profile
                                 WHERE Name = :'NCP Sales' ];

        List<User> users = new List<User>{
            new User( Alias = 'none', Email = 'NCP_AzureMapsCC_Test@nestle.com.none.invalid',
                    EmailEncodingKey = 'UTF-8', IsActive = true, LastName = 'Non-VP/Dir',
                    LanguageLocaleKey = 'en_US', LocaleSidKey = 'en_US', ProfileId = sales[0].Id,
                    TimeZoneSidKey = 'GMT', UserName = 'NCP_AzureMapsCC_Test@nestle.com.none.ncp' ),
            new User( Alias = 'vp-dir', Email = 'NCP_AzureMapsCC_Test@nestle.com.vp-dir.invalid',
                    EmailEncodingKey = 'UTF-8', IsActive = true, LastName = 'VP/Dir',
                    LanguageLocaleKey = 'en_US', LocaleSidKey = 'en_US', ProfileId = sales[0].Id,
                    TimeZoneSidKey = 'GMT', UserName = 'NCP_AzureMapsCC_Test@nestle.com.vp-dir.ncp',
                    UserRoleId = vpDirs[0].Id )
        };
        insert users;

        // add created users to the "NCP Users" public group for sharing purposes
        List<Group> ncp = [ SELECT Id, DeveloperName
                              FROM Group
                             WHERE DeveloperName = :'NCP_Users' ];
        List<GroupMember> ncpUsers = new List<GroupMember>();
        for ( User u : users ) {
            ncpUsers.add( new GroupMember( GroupId = ncp[0].Id, UserOrGroupId = u.Id ) );
        }
        insert ncpUsers;
    }


    /**
     *  (To be called from inside Test.startTest()-Test.stopTest()) Creates test records.
     *  @name       createData
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @since      3.0
     *  @version    3.0
     */
    private static void createData() {
        data = new Map<String, SObject>();

        List<Account> accts = new List<Account>();
        for ( Integer i = 0; i < NUM_ACCTS; ++i ) {
            accts.add( new Account(
                Name = ('Account ' + i),
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect').getRecordTypeId(),
                ShippingLatitude = 0,
                ShippingLongitude = 0,
                Account_Type__c = 'Prospect Account' ) );
        }
        insert accts;

        // create AccountShare records manually to mimic criteria-based sharing rule
        List<Group> ncp = [ SELECT Id, DeveloperName
                              FROM Group
                             WHERE DeveloperName = :'NCP_Users' ];
        List<AccountShare> shares = new List<AccountShare>();
        for ( Account a : accts ) {
            shares.add( new AccountShare( AccountId = a.Id, AccountAccessLevel = 'Edit',
                    OpportunityAccessLevel = 'Edit', UserOrGroupId = ncp[0].Id, RowCause = 'manual' ) );
        }
        insert shares;

        List<User> testUsers = [ SELECT Id, Alias
                                   FROM User
                                  WHERE Alias in (:'none', :'vp-dir')];
        for ( User u : testUsers ) {
            data.put( 'user--' + u.Alias, u );
        }

        List<AccountTeamMember> atms = new List<AccountTeamMember>();
        for ( Integer i = 0; i < NUM_ACCT_TEAMS; ++i ) {
            atms.add( new AccountTeamMember( AccountId = accts[i].Id,
                    UserId = data.get('user--none').Id ) );
        }
        insert atms;
    }

    /* END TEST SETUP ------------------------------------------------------- */

    /**
     *  Tests 'NCP_AzureMapsCC.getMarkers()' as a non-VP/Dir. user.
     *  @name       testGetMarkersNoRole
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @since      3.0
     *  @version    3.0
     */
    @isTest
    static void testGetMarkersNoRole() {
        Integer acctCount;

        Test.startTest();
            createData();
            System.runAs( (User)data.get('user--none') ) {
                acctCount = NCP_AzureMapsCC.getMarkers().size();
            }
        Test.stopTest();

        System.assertEquals( NUM_ACCT_TEAMS, acctCount,
                'For a user without a VP/Dir. role, the returned accounts should ' +
                'be those related to the user\'s Account Teams.' );
    }


    /**
     *  Tests 'NCP_AzureMapsCC.getMarkers()' a non-VP/Dir. user.
     *  @name       testGetMarkersVpDir
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @since      3.0
     *  @version    3.0
     */
    @isTest
    static void testGetMarkersVpDir() {
        Integer acctCount;

        Test.startTest();
            createData();
            System.runAs( (User)data.get('user--vp-dir') ) {
                acctCount = NCP_AzureMapsCC.getMarkers().size();
            }
        Test.stopTest();

        System.assertEquals( NUM_ACCTS, acctCount,
                'For a user with a VP/Dir. role, the returned accounts should be all Accounts.' );
    }

}
