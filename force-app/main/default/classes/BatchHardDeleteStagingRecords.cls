/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : June 12, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchHardDeleteStagingRecords
* Summary         : If the staging table receives high volume incorrect data from the SAP system. This job will require the hard deletion of the staging table with 
                    proper Nestle Salesforce Architect Approval. 
********************************************************************************************************************************************************/            
/*
* Revision History : June 12, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class BatchHardDeleteStagingRecords implements Database.Batchable<sObject> {
    String strQuery;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        if(System.Label.PricingHardDeleteIsActiveStagingRecords == 'TRUE') {
            strQuery = System.Label.PricingHardDeleteStagingRecords; 
        }
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        if(!scope.isEmpty()) {
            Database.delete(scope, false);
            Database.emptyRecycleBin(scope);
        }
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}