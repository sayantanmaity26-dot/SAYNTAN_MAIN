/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : May 06, 2024
* Group           : Listings and Pricing Validation
* Class Name      : PricebookEntryStagingTrigger
* Summary         : This PricebookEntryStaging Trigger class is used to contain the logic for uncheck any Staging existing entries.
***********************************************************************************************************************************/            
/*
* Revision History : May 06, 2024 Cognizant Technology Solutions IT Team (created)

*/
trigger PricebookEntryStagingTrigger on PricebookEntry_Staging__c (before insert) {
    if (Trigger.isInsert) {
        if (Trigger.isBefore) {
            Set<String> externalIds = new Set<String>();
            Map<String, PricebookEntry_Staging__c> stagingPricebookMap = new Map<String, PricebookEntry_Staging__c>();
            for(PricebookEntry_Staging__c eachPricebookEntrys: trigger.new) {
                if(eachPricebookEntrys.Account_DisChan_Product2_ExtID__c != NULL) {
                    externalIds.add(eachPricebookEntrys.Account_DisChan_Product2_ExtID__c);
                    stagingPricebookMap.put(eachPricebookEntrys.Account_DisChan_Product2_ExtID__c, eachPricebookEntrys); 
                }
            }
            
            List<PricebookEntry_Staging__c> stagingList = [SELECT Id, isLatest__c, Account_DisChan_Product2_ExtID__c, Sales_UnitOfMeasure__c  FROM PricebookEntry_Staging__c WHERE Account_DisChan_Product2_ExtID__c =: externalIds];
            if(!stagingList.isEmpty()) {
                List<PricebookEntry_Staging__c> pricebookEntryList = new List<PricebookEntry_Staging__c>();
                for(PricebookEntry_Staging__c eachPricebookEntrys: stagingList) {
                   if(eachPricebookEntrys.Sales_UnitOfMeasure__c == stagingPricebookMap.get(eachPricebookEntrys.Account_DisChan_Product2_ExtID__c).Sales_UnitOfMeasure__c) {
                        if(eachPricebookEntrys.isLatest__c == TRUE) {
                            PricebookEntry_Staging__c pricebookObj = new PricebookEntry_Staging__c();
                            pricebookObj.isLatest__c = false;
                            pricebookObj.Id = eachPricebookEntrys.Id;
                            pricebookEntryList.add(pricebookObj);
                        }
                    }
                }
                
                if(!pricebookEntryList.isEmpty()) {
                    update pricebookEntryList;
                }
            }
        } 
    }
}