/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchDataArchivingStagingHistory
* Summary         : This Batchable class is used to contain the logic and methods for Weekly Job Records older than the last 90 days are deleted from 
					the PricebookEntry History object.  
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)
  July 01, Added Custom Label for SOQL Query.
*/
public class BatchDataArchivingStagingHistory implements Schedulable, Database.Batchable<sObject> {
    
     public void execute(SchedulableContext BC) {
        BatchDataArchivingStagingInvalid batchJob = new BatchDataArchivingStagingInvalid();
        Database.executeBatch(batchJob, 200);
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = System.Label.PricebookArchivingStagingHistory;
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_History__c> scope) {
  
        delete scope;
    }
    
    public void finish(Database.BatchableContext info) {  
        
    } 
}