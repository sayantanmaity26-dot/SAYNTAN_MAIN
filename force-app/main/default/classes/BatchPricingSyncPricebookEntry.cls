/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchPricingSyncPricebookEntry
* Summary         : This Batchable class is used to contain the logic and methods for existing all duplicate, success and failure records are moved to the 
Salesforce Staging History table.
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class BatchPricingSyncPricebookEntry implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = 'SELECT Id, Name, Percent__c, Account_DisChan_Product2_ExtID__c, Base_Price__c, Currency__c, PricebookEntry_Id__c, Distribution_Channel__c,' 
            + ' Failure_Description__c, IsActive__c, isLatest__c, IsDuplicate__c, IsFailure__c, IsProcessed__c, IsValid__c, Pricebook2Id__c, Product2Id__c,'
            + ' Sales_UnitOfMeasure__c, Pricebook_SF_Id__c, Product_SF_Id__c, UnitPrice__c FROM PricebookEntry_Staging__c' 
            + ' WHERE IsValid__c = TRUE AND isLatest__c = TRUE  AND IsProcessed__c = FALSE';
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        
        //system.debug('scope'+scope);
        Map<String, PricebookEntry> priceBookEntryList = new Map<String, PricebookEntry>();
        List<PricebookEntry_Staging__c> priceBookEntryStagingList = new List<PricebookEntry_Staging__c>();
        
        for(PricebookEntry_Staging__c eachPricebookEntry: scope) {
            PricebookEntry pricebookEntryObj = new PricebookEntry();
            pricebookEntryObj.Percent__c = eachPricebookEntry.Percent__c;
            pricebookEntryObj.Account_DisChan_Product2_ExtID__c = eachPricebookEntry.Account_DisChan_Product2_ExtID__c;
            pricebookEntryObj.Base_Price__c = eachPricebookEntry.Base_Price__c;
            pricebookEntryObj.Currency__c = eachPricebookEntry.Currency__c;
            pricebookEntryObj.Distribution_Channel__c = eachPricebookEntry.Distribution_Channel__c;
            pricebookEntryObj.Pricebook2Id = eachPricebookEntry.Pricebook_SF_Id__c;
            pricebookEntryObj.Product2Id = eachPricebookEntry.Product_SF_Id__c;
            pricebookEntryObj.Sales_UnitOfMeasure__c = eachPricebookEntry.Sales_UnitOfMeasure__c;
            pricebookEntryObj.UnitPrice = eachPricebookEntry.UnitPrice__c;
            pricebookEntryObj.IsActive = eachPricebookEntry.IsActive__c;
            pricebookEntryObj.Id = eachPricebookEntry.PricebookEntry_Id__c;
            priceBookEntryList.put(eachPricebookEntry.Account_DisChan_Product2_ExtID__c, pricebookEntryObj);
        }
        
        if(!priceBookEntryList.isEmpty()) {
            //Schema.SObjectField ftoken = PricebookEntry.Fields.Account_DisChan_Product2_ExtID__c;
            Database.UpsertResult[] srList = Database.Upsert(priceBookEntryList.values(), false);
            //System.debug('isUpsert done!! ....................');
            List<PricebookEntry> objList = new List<PricebookEntry>();
            objList.addAll(priceBookEntryList.values());
            updateErrorStagingRecords(srList, objList);
        } 
    }
    
    public void finish(Database.BatchableContext info) {  
        BatchPricingSyncStagingHistory batchJob = new BatchPricingSyncStagingHistory();
        Database.executeBatch(batchJob, 200);
    } 
    
    //Method to update the failed record on priceBook Entry Staging Object
    public static void updateErrorStagingRecords(List<Database.UpsertResult> saveResults, List<PricebookEntry> objectList) {
        try{
            //exception object list
            List<PricebookEntry_Staging__c> priceBookEntryStagingList = new List<PricebookEntry_Staging__c>();
            Set<String> extIds = new Set<String>();
            Map<String, String> extStagingMap = new Map<String, String>();
            for(PricebookEntry eachRecords: objectList) {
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
                    //add the code here if you want to do something in success case
                    pricebookStgObj.Id = extStagingMap.get(recordId);
                    pricebookStgObj.IsProcessed__c = true;
                    //System.debug('isSuccess!! ' + extStagingMap.get(recordId));
                }//exception case
                else if(!saveResults.get(i).isSuccess()) {
                    // Operation failed, so get all exception        
                    Database.Error dbError = saveResults.get(i).getErrors().get(0);
                    //system.debug('Failed record id: '+ (String) objectList[i].get('Id'));
                    pricebookStgObj.IsFailure__c = true;
                    pricebookStgObj.Failure_Description__c = dbError.getStatusCode() + ': ' + dbError.getMessage();
                    pricebookStgObj.Id = extStagingMap.get(recordId);
                    //System.debug('error has occurred.' + dbError.getStatusCode() + ': ' + dbError.getMessage());                    
                    //System.debug('fields that affected this error: ' + dbError.getFields());
                    //System.debug('isFailure!! ' + extStagingMap.get(recordId));
                }
                priceBookEntryStagingList.add(pricebookStgObj);
            }
            //system.debug('priceBookEntryStagingList Size:'+ priceBookEntryStagingList.size());
            if (!priceBookEntryStagingList.isEmpty()) {
                //System.debug('isUpdate!! ....................');
                update priceBookEntryStagingList;
            }
        } catch(Exception e) {
            //System.debug('Exception has occured!! ' + e.getMessage());
        }
    }
}