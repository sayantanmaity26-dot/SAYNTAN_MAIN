public with sharing class RevenueGrowthLWCController {
    Public static boolean isUpdate = false;
    @InvocableMethod(label='create Revuenue Growth Records' description='Inserts the list of Revenue Growth Records' category='Revenue Growth')
    public static void createRecords(List<String> dealId){
        try {
            isUpdate = RevenueGrowthLWCHelper.updateRecords(dealId[0]);
            if(!isUpdate){
                RevenueGrowthLWCHelper.createRecords(dealId[0]);
            }
        } catch (Exception e) {throw new AuraHandledException(e.getMessage());}
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Revenue_Growth__c> getRecords(String productMix, String dealId){
        try {
            List<Revenue_Growth__c> revenueGrowthList = [select Id, Product_Category__c,Compound_type__c, Annual_Revenue__c, Avg_Weekly_LBS__c,Annual_LBS__c,
                                                         Core__c,Specialty__c,Limited__c,Total__c,Yr_1__c,Yr_2_Growth_over_Yr_1__c,
                                                         Yr_3_Growth_over_Yr_2__c,Yr_4_Growth_over_Yr_3__c,Yr_5_Growth_over_Yr_4__c
                                                         from Revenue_Growth__c where Compound_Type__c = :productMix
                                                        And Deal__c = :dealId];
            return revenueGrowthList;
        } catch (Exception e) {throw new AuraHandledException(e.getMessage());}
    }
}