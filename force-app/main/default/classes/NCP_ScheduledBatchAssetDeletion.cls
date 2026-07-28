/** Schedulable job to perform batch Asset deletion
 *  @name       NCP_ScheduledBatchAssetDeletion
 *  @author     Accenture
 *  @since      2.1.01
 *  @version    2.1.01
 */
global class NCP_ScheduledBatchAssetDeletion implements Schedulable {

    /** Scheduled job execution
     *  @name   execute
     *  @param  sc  SchedulableContext of scheduled job
     */
    global void execute(SchedulableContext sc) {
        /* pull equipment plant SAP IDs from custom label to build query */
        Set<String> sapIdSet = new Set<String>(
            String.escapeSingleQuotes(Label.Equipment_Plant_SAP_IDs).split(',')
        );
        String taQuery = 'Select Id From Asset Where Account.SAP_Ext_ID__c in :sapIdSet';

        /* create batch job with 'taQuery' string */
        NCP_BatchAssetDeletion bad = new NCP_BatchAssetDeletion(taQuery, sapIdSet);
        Id jobId = Database.executeBatch(bad);
        System.debug( '--> NCP_ScheduledBatchAssetDeletion.execute() .. ID of batch ' +
                'job is ' + jobId );
    }

}