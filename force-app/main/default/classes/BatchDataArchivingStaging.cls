/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchDataArchivingStaging
* Summary         : This Batchable class is used to contain the logic and methods for existing record of daily Job all successful & duplicate records are deleted from the staging object.
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class BatchDataArchivingStaging implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = 'SELECT Id, Name FROM PricebookEntry_Staging__c WHERE IsLatest__c = false OR (IsSync_History__c = TRUE AND IsProcessed__c = TRUE)'; 
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        
        delete scope;
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}