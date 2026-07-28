/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchPricingSyncStagingHistory
* Summary         : This Batchable class is used to contain the logic and methods for existing all duplicate, success and failure records are moved to the 
Salesforce Staging History table.
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)
* July 01, added IsLatest, PricebookEntry, Pricebook, and Product SF IDs sync from the PricebookEntry Staging Table to the PricebookEntry History Table.
*/
public class BatchPricingSyncStagingHistory implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        
        String strQuery = System.Label.PricingSyncStagingHistory;
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        
        List<PricebookEntry_History__c> priceBookEntryList = new List<PricebookEntry_History__c>();
        for(PricebookEntry_Staging__c eachPricebookEntry: scope) {
            PricebookEntry_History__c priceBookObj = new PricebookEntry_History__c();
            priceBookObj.Percent__c = eachPricebookEntry.Percent__c;
            priceBookObj.Account_DisChan_Product2_ExtID__c = eachPricebookEntry.Account_DisChan_Product2_ExtID__c;
            priceBookObj.Base_Price__c = eachPricebookEntry.Base_Price__c;
            priceBookObj.Currency__c = eachPricebookEntry.Currency__c;
            priceBookObj.Distribution_Channel__c = eachPricebookEntry.Distribution_Channel__c;
            priceBookObj.Failure_Description__c = eachPricebookEntry.Failure_Description__c;
            priceBookObj.IsActive__c = eachPricebookEntry.IsActive__c;
            priceBookObj.IsFailure__c = eachPricebookEntry.IsFailure__c;
            priceBookObj.IsProcessed__c = eachPricebookEntry.IsProcessed__c;
            priceBookObj.IsValid__c = eachPricebookEntry.IsValid__c;
            priceBookObj.Pricebook2Id__c = eachPricebookEntry.Pricebook2Id__c;
            priceBookObj.Product2Id__c = eachPricebookEntry.Product2Id__c;
            priceBookObj.Sales_Unit_Of_Measure__c = eachPricebookEntry.Sales_UnitOfMeasure__c;
            priceBookObj.Unit_Price__c = eachPricebookEntry.UnitPrice__c;
            priceBookObj.IsLatest__c = eachPricebookEntry.IsLatest__c;
            priceBookObj.Pricebook_SF_Id__c = eachPricebookEntry.Pricebook_SF_Id__c;
            priceBookObj.PricebookEntry_Id__c = eachPricebookEntry.PricebookEntry_Id__c;
            priceBookObj.Product_SF_Id__c = eachPricebookEntry.Product_SF_Id__c;
            priceBookEntryList.add(priceBookObj);
        }
        
        if(!priceBookEntryList.isEmpty()) { 
            Database.SaveResult[] results = Database.insert(priceBookEntryList, false);
            List<PricebookEntry_History__c> objList = new List<PricebookEntry_History__c>();
            objList.addAll(priceBookEntryList);
            updateStatusStagingRecords(results, objList);
        }
    }
    
    public void finish(Database.BatchableContext info) {  
        BatchDataArchivingStaging batchJob = new BatchDataArchivingStaging();
        Database.executeBatch(batchJob, 200);
    } 
    
    public static void updateStatusStagingRecords(List<Database.SaveResult> saveResults, List<PricebookEntry_History__c> objectList) {
        try {
            List<PricebookEntry_Staging__c> priceBookEntryStagingList = new List<PricebookEntry_Staging__c>();
            Set<String> extIds = new Set<String>();
            Map<String, String> extStagingMap = new Map<String, String>();
            for(PricebookEntry_History__c eachRecords: objectList) {
                extIds.add(eachRecords.Account_DisChan_Product2_ExtID__c); 
            }
            
            for(PricebookEntry_Staging__c eachRecords: [SELECT Id, Name, Account_DisChan_Product2_ExtID__c FROM  PricebookEntry_Staging__c WHERE Account_DisChan_Product2_ExtID__c =: extIds]) {
                extStagingMap.put(eachRecords.Account_DisChan_Product2_ExtID__c, eachRecords.Id); 
            }
            
            for( integer i=0; i < saveResults.size(); i++ ) {
                PricebookEntry_Staging__c pricebookStgObj = new PricebookEntry_Staging__c();
                String recordId, recordName = '';
                if(!objectList.isEmpty()){
                    recordId = (String) objectList[i].get('Account_DisChan_Product2_ExtID__c');
                }
                if (saveResults.get(i).isSuccess()) {
                    pricebookStgObj.Id = extStagingMap.get(recordId);
                    pricebookStgObj.IsSync_History__c = true;
                    priceBookEntryStagingList.add(pricebookStgObj);
                } else {
                    system.debug('----Failed records------');                
                }
            }
            if (!priceBookEntryStagingList.isEmpty()) {
                Database.update(priceBookEntryStagingList, false);
            }
        } catch(Exception e) {
            System.debug('Exception has occured!! ' + e.getMessage());
        }
    }
}