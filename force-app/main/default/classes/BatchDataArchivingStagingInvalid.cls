/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : June 02, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchDataArchivingStagingInvalid
* Summary         : This Batchable class is used to contain the logic and methods for Weekly Job Invalid Records older than the last Weekly days are deleted from 
the PricebookEntry Staging object.  
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class BatchDataArchivingStagingInvalid implements Schedulable, Database.Batchable<sObject> {
    
    public void execute(SchedulableContext BC) {
        BatchDataArchivingStagingInvalid batchJob = new BatchDataArchivingStagingInvalid();
        Database.executeBatch(batchJob, 200);
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = 'SELECT Id, Name FROM PricebookEntry_Staging__c WHERE IsValid__c = FALSE AND CreatedDate < LAST_WEEK';
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        
        delete scope;
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}