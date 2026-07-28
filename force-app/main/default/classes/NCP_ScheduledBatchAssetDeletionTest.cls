/** Test class for 'NCP_ScheduledBatchAssetDeletion'
 *  @name       NCP_ScheduledBatchAssetDeletionTest
 *  @author     Accenture
 *  @since      2.1.01
 *  @version    2.2
 */
@IsTest(seeAllData=false)
class NCP_ScheduledBatchAssetDeletionTest {

    /** Sets up test data for class
     *  @name   setup
     */
    @testSetup
    static void setup() {
        /* use SAP IDs for equipment plants from custom label */
        Set<String> sapIdSet = new Set<String>(
            String.escapeSingleQuotes(Label.Equipment_Plant_SAP_IDs).split(',')
        );

        List<Account> plantAcctList = new List<Account>();
        for ( String sapId : sapIdSet ) {
            plantAcctList.add( new Account(
                Name = 'Plant #' + sapId,
                RecordTypeId = Schema.Account.SObjectType.getDescribe().getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId(),
                Account_Type__c = 'SAP Account',
                SAP_Ext_ID__c = sapId
            ) );
        }
        insert plantAcctList;

        List<Asset> plantAssetList = new List<Asset>();
        for ( Account acct : plantAcctList ) {
            Integer assetCount = Integer.valueof( Math.random() * 10 );
            for ( Integer i = 0; i < ( assetCount > 0 ? assetCount : 1 ); ++i ) {
                plantAssetList.add( new Asset(
                    AccountId = acct.Id,
                    Name = 'Asset ' + i + ' on SAP #' + acct.SAP_Ext_ID__c
                ) );
            }
        }
        insert plantAssetList;
    }

    @isTest
    static void testExecute() {
        Test.startTest();
            System.assertNotEquals( 0, [ Select count() From Asset ],
                    'Before the job fires, there should be Asset records' );

            /* create and execute job */
            NCP_ScheduledBatchAssetDeletion scheduledBad =
                    new NCP_ScheduledBatchAssetDeletion();
            DateTime sched = ( System.now() ).addHours(2);
            Id jobId = System.schedule(
                'NCP_ScheduledBatchAssetDeletionTest',
                sched.second() + ' ' + sched.minute() + ' ' + sched.hour() + ' '
                        + sched.day() + ' ' + sched.month() + ' ? ' + sched.year(),
                scheduledBad
            );
            scheduledBad.execute(null);
        Test.stopTest();

        System.assertEquals( 0, [ Select count() From Asset ],
                'After the job fires, there should not be Asset records' );
    }

}
