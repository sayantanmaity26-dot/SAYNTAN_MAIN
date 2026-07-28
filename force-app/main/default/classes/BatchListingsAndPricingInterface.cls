/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : February 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : BatchListingsAndPricingInterface
* Summary         : This Batchable class is used to contain the logic and methods for Existing record of production environment and Execute a batch 
Apex from Developer Console uning Execute Anonymous Window.
********************************************************************************************************************************************************/            
/*
* Revision History : February 06, 2024 Cognizant Technology Solutions IT Team (created)

*/
global class BatchListingsAndPricingInterface implements Schedulable, Database.Batchable<sObject> {
    
    global void execute(SchedulableContext BC) {
        BatchListingsAndPricingInterface batchJob = new BatchListingsAndPricingInterface();
        Database.executeBatch(batchJob, 200);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = 'SELECT Id, Name, Sales_UnitOfMeasure__c, PricebookEntry_Id__c, Pricebook_SF_Id__c, Product_SF_Id__c, Pricebook2Id__c, Product2Id__c, Account_DisChan_Product2_ExtID__c FROM PricebookEntry_Staging__c' 
            + ' WHERE IsProcessed__c = FALSE AND IsLatest__c = TRUE'; 
        return Database.getQueryLocator(strQuery);
    }
    
    global void execute(Database.BatchableContext BC, List<PricebookEntry_Staging__c> scope) {
        
        Set<String> productIds = new Set<String>();
        Set<String> pricebookIds = new Set<String>();
        Set<String> accountDisChanExtIds = new Set<String>();
        Map<String, String> checkExtarnalIds = new Map<String, String>();
        Map<String, String> baseUnitofMeasure = new Map<String, String>();
        List<PricebookEntry_Staging__c> pricebookEntryList = new List<PricebookEntry_Staging__c>();
        
        for(PricebookEntry_Staging__c eachPricebookEntry: scope) {
            if(eachPricebookEntry.Product2Id__c != NULL) {
                productIds.add(eachPricebookEntry.Product2Id__c);
            }
            
            if(eachPricebookEntry.Pricebook2Id__c != NULL) {
                pricebookIds.add(eachPricebookEntry.Pricebook2Id__c);
            }
            
            if(eachPricebookEntry.Account_DisChan_Product2_ExtID__c != NULL) {
                accountDisChanExtIds.add(eachPricebookEntry.Account_DisChan_Product2_ExtID__c);
            }
        }
        
        for(Pricebook2 eachPricebook: [SELECT Id, Account_DistributionChannel_ExtID__c FROM Pricebook2 WHERE Account_DistributionChannel_ExtID__c =: pricebookIds]) {
            if(eachPricebook.Account_DistributionChannel_ExtID__c != NULL) {
                checkExtarnalIds.put(eachPricebook.Account_DistributionChannel_ExtID__c, eachPricebook.Id);
            }
        }
        
        for(Product2 eachProduct: [SELECT Id, Base_UoM__c, Sales_UoM__c, SAP_Ext_Id__c FROM Product2 WHERE SAP_Ext_Id__c =: productIds]) {
            if(eachProduct.SAP_Ext_Id__c != NULL) {
                checkExtarnalIds.put(eachProduct.SAP_Ext_Id__c, eachProduct.Id);
                baseUnitofMeasure.put(eachProduct.SAP_Ext_Id__c, eachProduct.Sales_UoM__c);
            }
        }
        
        for(PricebookEntry eachPricebookEntry: [SELECT Id, Account_DisChan_Product2_ExtID__c FROM PricebookEntry WHERE Account_DisChan_Product2_ExtID__c =: accountDisChanExtIds]) {
            if(eachPricebookEntry.Account_DisChan_Product2_ExtID__c != NULL) {
                checkExtarnalIds.put(eachPricebookEntry.Account_DisChan_Product2_ExtID__c, eachPricebookEntry.Id);
            }
        }
        
        for(PricebookEntry_Staging__c eachPricebookEntry: scope) {
            if(checkExtarnalIds.containsKey(eachPricebookEntry.Pricebook2Id__c) && checkExtarnalIds.containsKey(eachPricebookEntry.Product2Id__c)) {
                if(baseUnitofMeasure.get(eachPricebookEntry.Product2Id__c) == eachPricebookEntry.Sales_UnitOfMeasure__c) {
                    PricebookEntry_Staging__c objPricebookEntry = new PricebookEntry_Staging__c();
                    objPricebookEntry.IsValid__c = true;
                    objPricebookEntry.Pricebook_SF_Id__c = checkExtarnalIds.get(eachPricebookEntry.Pricebook2Id__c);
                    objPricebookEntry.Product_SF_Id__c = checkExtarnalIds.get(eachPricebookEntry.Product2Id__c);
                    objPricebookEntry.PricebookEntry_Id__c = checkExtarnalIds.get(eachPricebookEntry.Account_DisChan_Product2_ExtID__c);
                    objPricebookEntry.Id = eachPricebookEntry.Id;
                    pricebookEntryList.add(objPricebookEntry);
                }
            }
        }
        
        if(!pricebookEntryList.isEmpty()) {
            update pricebookEntryList;
        }
    }
    
    global void finish(Database.BatchableContext info) {  
        BatchPricingSyncPricebookEntry batchJob = new BatchPricingSyncPricebookEntry();
        Database.executeBatch(batchJob, 200);
    } 
}