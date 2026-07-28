/**
 *  @name           ManageAccountTeamCC_Test
 *  @author         Accenture
 *  @description    Test class for 'ManageAccountTeamCC'
 */
@IsTest(seeAllData=false)
global class ManageAccountTeamCC_Test {

    static Map<String, SObject> dataMap;
public static string ACC_PROSPECT='acct--prospect';
    public static string ACC_SAP='acct--sap';
    public static string ACC_ISAR='u--isar';
    public static string ACC_SALES='u--sales';
    @isTest
    static void dataSetup() {
        dataMap = new Map<String, SObject>();

        List<Account> acctList = new List<Account>{
            new Account( Name = 'A Prospect', Account_Type__c = 'Prospect Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' ),
            new Account( Name = 'A Prospect', Account_Type__c = 'SAP Account',
                    Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
                    Route_To_Market__c = 'Direct Only', Segment__c = '0611',
                    IndustryCode__c = '061113' )
        };
        insert acctList;
        dataMap.put( ACC_PROSPECT, acctList[0] );
        dataMap.put( ACC_SAP, acctList[1] );

        List<User> uList = new List<User>{
            new User( Alias = 'isar', Email = 'isar.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'ISAR', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP ISAR' ].Id,
                    TimeZoneSidKey = 'America/Los_Angeles', Username = 'isar.test@nestle.com.ncp.invalid' ),
            new User( Alias = 'sales', Email = 'sales.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'Sales', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    TimeZoneSidKey = 'America/Los_Angeles', Username = 'sales.test@nestle.com.ncp.invalid' )
        };
        insert uList;
        dataMap.put( ACC_ISAR, uList[0] );
        dataMap.put( ACC_SALES, uList[1] );

        List<AccountTeamMember> atmList = new List<AccountTeamMember>{
            new AccountTeamMember( AccountId = dataMap.get(ACC_PROSPECT).Id,
                    TeamMemberRole = 'ISAR', UserId = dataMap.get(ACC_ISAR).Id ),
            new AccountTeamMember( AccountId = dataMap.get(ACC_PROSPECT).Id,
                    TeamMemberRole = 'BDM', UserId = dataMap.get(ACC_SALES).Id ),
            new AccountTeamMember( AccountId = dataMap.get(ACC_SAP).Id,
                    TeamMemberRole = 'ISAR', UserId = dataMap.get(ACC_ISAR).Id )
        };
        insert atmList;
        dataMap.put( 'atm--prospect-isar', atmList[0] );
        dataMap.put( 'atm--prospect-sales', atmList[1] );
        dataMap.put( 'atm--sap-isar', atmList[2] );
    }


    /**
     *  @name           testSetupManager
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Tests 'setupManager' method
     */
    @isTest
    static void testSetupManager() {
        dataSetup();
        Test.startTest();
            ManageAccountTeamCC.ManageWrapper nullMw =
                    ManageAccountTeamCC.setupManager( dataMap.get(ACC_ISAR).Id );
            ManageAccountTeamCC.ManageWrapper isarMw;
            System.runAs( (User)dataMap.get(ACC_ISAR) ) {
                isarMw = ManageAccountTeamCC.setupManager( dataMap.get(ACC_SAP).Id );
            }
            ManageAccountTeamCC.ManageWrapper salesProspectMw;
            System.runAs( (User)dataMap.get(ACC_SALES) ) {
                salesProspectMw = ManageAccountTeamCC.setupManager( dataMap.get(ACC_PROSPECT).Id );
            }
            ManageAccountTeamCC.ManageWrapper salesSapMw;
            System.runAs( (User)dataMap.get(ACC_SALES) ) {
                salesSapMw = ManageAccountTeamCC.setupManager( dataMap.get(ACC_SAP).Id );
            }
        Test.stopTest();

        System.assertEquals( null, nullMw );
        System.assert( isarMw.manageable );
        System.assertEquals( 1, isarMw.acctTeam.size() );
        System.assert( salesProspectMw.manageable );
        System.assertEquals( 2, salesProspectMw.acctTeam.size() );
        System.assert( !salesSapMw.manageable );
        System.assertEquals( null, salesSapMw.acctTeam );
    }


    /**
     *  @name           testDeleteAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Tests 'deleteAtm' method
     */
    @isTest
    static void testDeleteAtm() {
        dataSetup();
        Test.startTest();
            String delRes = ManageAccountTeamCC.deleteAtm( dataMap.get('atm--prospect-isar').Id );
        Test.stopTest();

        System.assertEquals( 2, [ Select count() From AccountTeamMember ] );
    }


    /**
     *  @name           testInsertAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Tests 'insertAtm' method
     */
    @isTest
    static void testInsertAtm() {
        dataSetup();
        Test.startTest();
            String inRes = ManageAccountTeamCC.insertAtm( dataMap.get(ACC_SAP).Id,
                    'ROS', dataMap.get(ACC_SALES).Id );
        Test.stopTest();

        System.assertEquals( 4, [ Select count() From AccountTeamMember ] );
        System.assertEquals( 1, [ Select count() From AccountTeamMember Where TeamMemberRole='ROS' ] );
    }


    /**
     *  @name           testUpdateAtm
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Tests 'updateAtm' method
     */
    @isTest
    static void testUpdateAtm() {
        dataSetup();
        Test.startTest();
            String upRes = ManageAccountTeamCC.updateAtm( dataMap.get('atm--sap-isar').Id,
                    'ROS', dataMap.get(ACC_ISAR).Id );
        Test.stopTest();

        System.assertEquals( 3, [ Select count() From AccountTeamMember ] );
        System.assertEquals( 1, [ Select count() From AccountTeamMember Where TeamMemberRole='ROS' ] );
    }


    /**
     *  @name           testManageWrapperConstructor
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @description    Tests ManageWrapper constructor
     */
    @isTest
    static void testManageWrapperConstructor() {
        Test.startTest();
            ManageAccountTeamCC.ManageWrapper mw = new ManageAccountTeamCC.ManageWrapper(
                true,
                new List<AccountTeamMember>(),
                null
            );
        Test.stopTest();

        System.assert( mw.manageable );
        System.assertEquals( 0, mw.acctTeam.size() );
    }
    
    @isTest
    static void testSetupManagerRole(){
        List<User> userList = new List<User>{
            new User( Alias = 'manager', Email = 'manager.test@nestle.com.invalid',
                    EmailEncodingKey = 'UTF-8', FirstName = 'Manager', LanguageLocaleKey = 'en_US',
                    LastName = 'Test', LocaleSidKey = 'en_US',
                    ProfileId= [ Select Id From Profile Where Name='NCP Sales' ].Id,
                    UserRoleId= [ Select Id From UserRole Where DeveloperName='Sr_Manager_South'].Id,
                    TimeZoneSidKey = 'America/Los_Angeles', Username = 'manager.test@nestle.com.ncp.invalid')};
        insert userList;
        
        Test.startTest();
        
        ManageAccountTeamCC.ManageWrapper managerMw;
        ManageAccountTeamCC.ManageWrapper srManagerMw;
        System.runAs(userList[0]){
            Account acct1 = new Account( Name = 'A Prospect', Account_Type__c = 'SAP Account',
            Banner__c = 'B0001', Price_Group__c = 'UJ', Region__c = 'F50',
            Route_To_Market__c = 'Direct Only', Segment__c = '0611',
            IndustryCode__c = '061113', Brands__c = 'BR0007');
        
        	insert acct1;
            managerMw = ManageAccountTeamCC.setupManager(acct1.Id );
		}
        Test.stopTest();
        
        //System.assert(managerMw.manageable);
    }

}