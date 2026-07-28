public with sharing class PriceInfoAuraController {
    @AuraEnabled
    public static List<wrapperPricingMatrix> getRecord(String recordId)
    {
        List<wrapperPricingMatrix> pricingList = new List<wrapperPricingMatrix>();
        wrapperPricingMatrix corePricing = new wrapperPricingMatrix('Core');
        pricingList.add(corePricing);
        wrapperPricingMatrix specialtyPricing = new wrapperPricingMatrix('Specialty');
        pricingList.add(specialtyPricing);
        wrapperPricingMatrix LimitedPricing = new wrapperPricingMatrix('Limited');  
        pricingList.add(LimitedPricing);
        wrapperPricingMatrix WeightedAvg = new wrapperPricingMatrix('Weighted Avg.');
        pricingList.add(WeightedAvg);
        
        for(Revenue_Growth__c rgRecord :  [SELECT Id, Name, Core_Listpricing__c, Core_Discountedpricing__c, Limited_Discountedpricing__c, 
                                           Limited_Listpricing__c, Specialty_Discountedpricing__c, Specialty_Listpricing__c, 
                                           Weighted_Avg_Discountedpricing__c, Weighted_Avg_Listpricing__c, Compound_Type__c,Product_Category__c,Total__c
                                           FROM Revenue_Growth__c where Deal__r.Proforma__c = :recordId and Compound_Type__c = 'Coffee' 
                                           and RecordType.Name = 'New Deal Revenue Growth']){
                                               if(rgRecord.Product_Category__c == 'SBUX'){
                                                   //Core
                                                   corePricing.Sbuxtotal = rgRecord.Total__c <> 100;
                                                   corePricing.SbuxList = rgRecord.Core_Listpricing__c.setScale(2);
                                                   corePricing.SbuxDiscountList = rgRecord.Core_Discountedpricing__c.setScale(2);
                                                   //Specialty                                                   
                                                   specialtyPricing.Sbuxtotal = rgRecord.Total__c <> 100;
                                                   specialtyPricing.SbuxList = rgRecord.Specialty_Listpricing__c.setScale(2);
                                                   specialtyPricing.SbuxDiscountList = rgRecord.Specialty_Discountedpricing__c.setScale(2);
                                                   //Limited
                                                   LimitedPricing.Sbuxtotal = rgRecord.Total__c <> 100;
                                                   LimitedPricing.SbuxList = rgRecord.Limited_Listpricing__c.setScale(2);
                                                   LimitedPricing.SbuxDiscountList = rgRecord.Limited_Discountedpricing__c.setScale(2);
                                                   //Weighted Avg                                                   
                                                   WeightedAvg.Sbuxtotal = rgRecord.Total__c <> 100;
                                                   WeightedAvg.SbuxList = rgRecord.Weighted_Avg_Listpricing__c.setScale(2);
                                                   WeightedAvg.SbuxDiscountList = rgRecord.Weighted_Avg_Discountedpricing__c.setScale(2);
                                               }
                                               if(rgRecord.Product_Category__c == 'SBC'){
                                                   //Core                                                   
                                                   corePricing.Sbctotal = rgRecord.Total__c <> 100;
                                                   corePricing.SbcList = rgRecord.Core_Listpricing__c.setScale(2);
                                                   corePricing.SbcDiscountList = rgRecord.Core_Discountedpricing__c.setScale(2);
                                                   //Specialty                                                                                                    
                                                   specialtyPricing.Sbctotal = rgRecord.Total__c <> 100;
                                                   specialtyPricing.SbcList = rgRecord.Specialty_Listpricing__c.setScale(2);
                                                   specialtyPricing.SbcDiscountList = rgRecord.Specialty_Discountedpricing__c.setScale(2);
                                                   //Limited
                                                   LimitedPricing.Sbctotal = rgRecord.Total__c <> 100;
                                                   LimitedPricing.SbcList = rgRecord.Limited_Listpricing__c.setScale(2);
                                                   LimitedPricing.SbcDiscountList = rgRecord.Limited_Discountedpricing__c.setScale(2);
                                                   //Weighted Avg
                                                   WeightedAvg.Sbctotal = rgRecord.Total__c <> 100;
                                                   WeightedAvg.SbcList = rgRecord.Weighted_Avg_Listpricing__c.setScale(2);
                                                   WeightedAvg.SbcDiscountList = rgRecord.Weighted_Avg_Discountedpricing__c.setScale(2);
                                               }
                                               
                                           }   
        return pricingList;
    }
        
    public class wrapperPricingMatrix{
        @AuraEnabled public string parameterName{get;set;}
        @AuraEnabled public Boolean Sbuxtotal{get;set;}
        @AuraEnabled public Decimal SbuxList{get;set;}
        @AuraEnabled public Decimal SbuxDiscountList{get;set;}        
        @AuraEnabled public Boolean Sbctotal{get;set;}
        @AuraEnabled public Decimal SbcList{get;set;}
        @AuraEnabled public Decimal SbcDiscountList{get;set;}
        
        public wrapperPricingMatrix(String pn){
            parameterName = pn;
            Sbuxtotal = true;
            SbuxList=0;
            SbuxDiscountList=0;
            Sbctotal = false;
            SbcList=0;
            SbcDiscountList=0;
        }
    }
}