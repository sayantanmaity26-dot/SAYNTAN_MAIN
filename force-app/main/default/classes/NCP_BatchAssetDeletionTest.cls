/** Test class for 'NCP_BatchAssetDeletion'
 *  @name       NCP_BatchAssetDeletionTest
 *  @author     Accenture
 *  @since      2.1.01
 *  @version    2.1.01
 */
@IsTest(seeAllData=false)
class NCP_BatchAssetDeletionTest {

    /** Sets up test data for class
     *  @name   setup
     */
    @testSetup
    static void setup() {
        List<Account> acctList = new List<Account>();
        Integer acctCount = Integer.valueof( Math.random() * 2 );
        for ( Integer i = 0; i < ( acctCount > 0 ? acctCount : 1 ); ++i ) {
            acctList.add( new Account(
                Name = 'Acct #' + i
            ) );
        }
        insert acctList;

        List<Asset> assetList = new List<Asset>();
        for ( Account acct : acctList ) {
            Integer assetCount = Integer.valueof( Math.random() * 100 );
            for ( Integer i = 0; i < ( assetCount > 0 ? assetCount : 1 ); ++i ) {
                assetList.add( new Asset(
                    AccountId = acct.Id,
                    Name = 'Asset ' + i
                ) );
            }
        }
        insert assetList;
    }


    @isTest
    static void testExecute() {
        Test.startTest();
            System.assertNotEquals( 0, [ Select count() From Asset ],
                    'Before the job fires, there should be Asset records' );

            /* create and execute job */
            NCP_BatchAssetDeletion bad = new NCP_BatchAssetDeletion(
                'Select Id From Asset',
                null
            );
            Id jobId = Database.executeBatch(bad);
        Test.stopTest();

        System.assertEquals( 0, [ Select count() From Asset ],
                'After the job fires, there should not be Asset records' );
    }

}
