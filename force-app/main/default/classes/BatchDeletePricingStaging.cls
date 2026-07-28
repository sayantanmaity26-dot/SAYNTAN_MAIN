/**********************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : 10 Feb 2025
* Class Name      : BatchDeletePricingStaging
* Summary         : This batch class is designed to delete records in the PricingStaging object on a weekly basis. 
                    It runs every Sunday at 12:00 AM EST, based on the condition set in the custom label.
***********************************************************/  
public class BatchDeletePricingStaging implements Schedulable, Database.Batchable<sObject> {
    String strQuery;   
     public void execute(SchedulableContext BC) {
        BatchDeletePricingStaging batchJob = new BatchDeletePricingStaging();
        Integer BatchSize = Integer.ValueOf(System.Label.DeletePricingStagingBatchSize.deleteWhitespace());
        Database.executeBatch(batchJob, BatchSize);
    }
    public Database.QueryLocator start(Database.BatchableContext BC) {
        if(System.Label.DeletePricingStagingRecords == 'TRUE') {
            strQuery = System.Label.DeletePricingStaging; 
        }
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricingStaging__c> scope) {
        if(!scope.isEmpty()) {
            Database.delete(scope, false);
            Database.emptyRecycleBin(scope);
        }
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}