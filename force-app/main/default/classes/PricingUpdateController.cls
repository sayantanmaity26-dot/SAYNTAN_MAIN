/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Feb 28th, 2024
* Class Name      : PricingUpdateController
* Summary         : This class updates PricebookEntry Object values from Pricebook Staging Object.
********************************************************************************************************************************************************/            
public class PricingUpdateController {
    @AuraEnabled
    //Method to update Pricebook Entry form PricebookStaging object
    public static String updatePricing(String accountId){
        try{
            
            Set<String> productIds = new Set<String>();
            Set<String> pricebookIds = new Set<String>();
            Set<String> accountDisChanExtIds = new Set<String>();
            Map<String, PricebookEntry> priceBookEntrySyncList = new Map<String, PricebookEntry>();
            Map<String, String> checkExtarnalIds = new Map<String, String>();
            Map<String, String> baseUnitofMeasure = new Map<String, String>();
            //System.debug('ac1'+accountId);
            List<Account> account = [select id,Pricebook_FinishedGoods__r.Name,Pricebook_TradeAssets__r.Name,Pricebook_FinishedGoods__r.Account_DistributionChannel_ExtID__c, Pricebook_TradeAssets__r.Account_DistributionChannel_ExtID__c  from account where Id =:accountId];
            //System.debug('ac'+account);
            List<string> pricebookFGandTA = new List<string>();
            String pricebookfg = account[0].Pricebook_FinishedGoods__r.Account_DistributionChannel_ExtID__c;
            pricebookFGandTA.add(pricebookfg);
            String pricebookta = account[0].Pricebook_TradeAssets__r.Account_DistributionChannel_ExtID__c;
            pricebookFGandTA.add(pricebookta);
            
            List<PricebookEntry_Staging__c> pricebookEntryList = [SELECT Id, Name, Percent__c, Account_DisChan_Product2_ExtID__c, Base_Price__c, Currency__c, Distribution_Channel__c,
                                                                  Failure_Description__c, IsActive__c, IsDuplicate__c, IsFailure__c, IsProcessed__c, IsValid__c, Pricebook2Id__c, Product2Id__c,
                                                                  Sales_UnitOfMeasure__c, Pricebook_SF_Id__c, Product_SF_Id__c, UnitPrice__c FROM PricebookEntry_Staging__c 
                                                                  WHERE Pricebook2Id__c IN:pricebookFGandTA AND IsLatest__c  = TRUE];
            
            for(PricebookEntry_Staging__c eachPricebookEntry: pricebookEntryList) {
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
            
            for(Pricebook2 eachPricebook: [SELECT Id, Account_DistributionChannel_ExtID__c FROM Pricebook2 WHERE Account_DistributionChannel_ExtID__c =:pricebookIds]) {
                if(eachPricebook.Account_DistributionChannel_ExtID__c != NULL) {
                    checkExtarnalIds.put(eachPricebook.Account_DistributionChannel_ExtID__c, eachPricebook.Id);
                }
            }
            
            for(Product2 eachProduct: [SELECT Id, Sales_UoM__c, SAP_Ext_Id__c FROM Product2 WHERE SAP_Ext_Id__c =: productIds]) {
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
            
            for(PricebookEntry_Staging__c eachPricebookEntry: pricebookEntryList) {
                system.debug('====>priceBookEntrySyncList-0'+ eachPricebookEntry);
                if(checkExtarnalIds.containsKey(eachPricebookEntry.Pricebook2Id__c) && checkExtarnalIds.containsKey(eachPricebookEntry.Product2Id__c)) {
                     system.debug('====>priceBookEntrySyncList Before Product');
                     system.debug('====>priceBookEntrySyncList Base Out'+baseUnitofMeasure.get(eachPricebookEntry.Product2Id__c));
                     system.debug('====>priceBookEntrySyncList Base Pricing Stage Out'+eachPricebookEntry.Sales_UnitOfMeasure__c);
                    if(baseUnitofMeasure.get(eachPricebookEntry.Product2Id__c) == eachPricebookEntry.Sales_UnitOfMeasure__c) {
                        system.debug('====>priceBookEntrySyncList Adding Product');
                        system.debug('====>priceBookEntrySyncList Size-0'+eachPricebookEntry.Account_DisChan_Product2_ExtID__c);
                        system.debug('PriceBookIds:='+checkExtarnalIds.get(eachPricebookEntry.Account_DisChan_Product2_ExtID__c));
                        System.Debug('Product2Id'+checkExtarnalIds.get(eachPricebookEntry.Product2Id__c));
                        System.Debug('PriceBook2Id'+checkExtarnalIds.get(eachPricebookEntry.Pricebook2Id__c));
                        PricebookEntry pricebookEntryObj = new PricebookEntry();
                        pricebookEntryObj.Percent__c = eachPricebookEntry.Percent__c;
                        pricebookEntryObj.Account_DisChan_Product2_ExtID__c = eachPricebookEntry.Account_DisChan_Product2_ExtID__c;
                        pricebookEntryObj.Base_Price__c = eachPricebookEntry.Base_Price__c;
                        pricebookEntryObj.Currency__c = eachPricebookEntry.Currency__c;
                        pricebookEntryObj.Distribution_Channel__c = eachPricebookEntry.Distribution_Channel__c;
                        pricebookEntryObj.Pricebook2Id = checkExtarnalIds.get(eachPricebookEntry.Pricebook2Id__c);
                        pricebookEntryObj.Product2Id = checkExtarnalIds.get(eachPricebookEntry.Product2Id__c);
                        pricebookEntryObj.Sales_UnitOfMeasure__c = eachPricebookEntry.Sales_UnitOfMeasure__c;
                        pricebookEntryObj.UnitPrice = eachPricebookEntry.UnitPrice__c;
                        pricebookEntryObj.IsActive = eachPricebookEntry.IsActive__c;
                        system.debug('PriceBookIds:='+checkExtarnalIds.get(eachPricebookEntry.Account_DisChan_Product2_ExtID__c));
                        if(checkExtarnalIds.containsKey(eachPricebookEntry.Account_DisChan_Product2_ExtID__c)){
                            pricebookEntryObj.Id = checkExtarnalIds.get(eachPricebookEntry.Account_DisChan_Product2_ExtID__c);
                        }
                        priceBookEntrySyncList.put(eachPricebookEntry.Account_DisChan_Product2_ExtID__c, pricebookEntryObj);
                    }
                }
            }
            
            system.debug('====>priceBookEntrySyncList-1'+ priceBookEntrySyncList.values());
            system.debug('====>priceBookEntrySyncList Size-1'+ priceBookEntrySyncList.Size());
            
            if(!priceBookEntrySyncList.isEmpty()) {
                system.debug('====>priceBookEntrySyncList-2'+ priceBookEntrySyncList.values());
                system.debug('====>priceBookEntrySyncList Size-2'+ priceBookEntrySyncList.Size());
                //Schema.SObjectField ftoken = PricebookEntry.Fields.Account_DisChan_Product2_ExtID__c;
                Database.UpsertResult[] srList = Database.upsert(priceBookEntrySyncList.values(),false);
                return 'Success';
            }
        }
        catch(exception e) {
            system.debug(e);
            throw new AuraHandledException(e.getMessage());
        }
        return 'No Records';
    }
}