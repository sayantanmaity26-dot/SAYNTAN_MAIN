/** Batch deletion job to delete Assets removed from Accounts; called via scheduled job.
 *  @name       NCP_BatchAssetDeletion
 *  @author     Accenture
 *  @since      2.1.01
 *  @version    2.1.01
 */
global class NCP_BatchAssetDeletion implements Database.Batchable<sObject> {

    private Integer successes;
    private Integer total;
    private final String assetLabel;
    private final String taQuery;
    private final Set<String> sapIdSet;

    /** Default constructor
     *  @name   NCP_BatchAssetDeletion
     *  @param  taQuery     String of query for trade assets
     *  @param  sapIdSet    Set of String with SAP IDs used by 'NCP_ScheduledBatchAssetDeletion'
     */
    global NCP_BatchAssetDeletion(String taQuery, Set<String> sapIdSet) {
        this.successes = 0;
        this.total = 0;
        this.assetLabel = Schema.Asset.SObjectType.getDescribe().getLabel();
        this.taQuery = taQuery;
        this.sapIdSet = sapIdSet;
    }


    /** Batch initialization
     *  @name   start
     *  @param  bc  Database.BatchableContext of batch job
     *  @return Database.QueryLocator with scope
     */
    global Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug( '--> NCP_BatchAssetDeletion.start() .. starting batch job' );
        return Database.getQueryLocator(this.taQuery);
    }


    /** Batch execution
     *  @name   execute
     *  @param  bc      Database.BatchableContext of batch job
     *  @param  scope   List<Asset> with records to be deleted
     */
    global void execute(Database.BatchableContext bc, List<sObject> scope) {
        this.total += scope.size();
        List<Database.DeleteResult> drList = Database.delete( (List<Asset>)scope, false );
        for ( Database.DeleteResult dr : drList ) {
            if ( dr.isSuccess() ) {
                /* increment success count for tracking */
                ++this.successes;
            } else {
                /* log all errors related to delete jobs */
                Id errId = dr.getId();
                for ( Database.Error err : dr.getErrors() ) {
                    System.debug( '--> ERROR in NCP_BatchAssetDeletion.execute() .. ' + assetLabel +
                            ' ID ' + errID + ', ' + err.getStatusCode() + ': ' + err.getMessage() );
                }
            }
        }
    }


    /** Batch finalization
     *  @name   finish
     *  @param  bc  Database.BatchableContext of batch job
     */
    global void finish(Database.BatchableContext bc) {
        System.debug( '--> NCP_BatchAssetDeletion.finish() .. successfully deleted ' +
                this.successes + ' of ' + this.total + ' ' + assetLabel + ' records' );
    }

}
