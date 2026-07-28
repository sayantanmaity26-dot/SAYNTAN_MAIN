/**
*    @author :  Cognizant Technology solutions  
*    @description : This batch class is used to update Pricing on Quote lines from snowflake pricing staging table
*	 @lastmodified : 04/15/2025
*/
public class snowflakeQuotePricingUpdateBatch implements Database.Batchable<SObject> {
    List<String> qutId;
    public snowflakeQuotePricingUpdateBatch(List<String> quoteId) {
        this.qutId = quoteId;
    }

   
    public Database.QueryLocator start(Database.BatchableContext context) {
        String quoteType;
        Quote quoteRec = [SELECT Id,Quote_Type__c FROM Quote WHERE Id =:qutId LIMIT 1 ];
        if(quoteRec.Quote_Type__c.contains('Finished Goods')){
            quoteType =  'FG';
        }else{
            quoteType = 'TA';
        }
        return Database.getQueryLocator([SELECT AccountSAPId__c, Active__c,Object_Id__c,Id, Sell_Unit_Of_Measure__c,Material_Number__c,Unit_Price__c,Base_Price__c,Discount__c  FROM PricingStaging__c WHERE Object_Id__c = :qutId AND Material_Type__c =:quoteType ]);
    }
    public void execute(Database.BatchableContext context, List<PricingStaging__c> scope) {
       
        system.debug('<<scope>>'+scope);
        Map<String,Decimal> unitPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> listPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> discountMap = new Map<String,Decimal>();
        Map<String,Boolean> productActiveMap = new Map<String,Boolean>();
        Map<String,String> productCodeMap = new Map<String,String>();
        List<QuoteLineItem> quoteLineLst = new List<QuoteLineItem>();
        List<Quote> quoteLst = new List<Quote>();
        for(PricingStaging__c iter : scope){
            unitPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c, iter.Unit_Price__c); 
            listPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Base_Price__c);
            discountMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Discount__c);
            productActiveMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Active__c);
            productCodeMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Material_Number__c);
        }
        for(Quote iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c FROM Quote WHERE Id = :qutId]){
            iter.Batch_Executed__c = true;
            quoteLst.add(iter);
        }
        system.debug('<<oppLst>>'+quoteLst);
        if(!quoteLst.isEmpty()){
            try{
                update quoteLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
        for(QuoteLineItem iter : [SELECT Id,unitPrice,List_Price__c,Discount__c,active__c,Product2.SAP_Ext_Id__c,Sell_Unit_Of_Measure__c FROM QuoteLineItem WHERE quoteId = :qutId]){
            if(iter.Product2.SAP_Ext_Id__c !=null && iter.Sell_Unit_Of_Measure__c !=null){
                    if(iter.Product2.SAP_Ext_Id__c == productCodeMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.Sell_Unit_Of_Measure__c)){
                    iter.unitPrice = unitPriceMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.Sell_Unit_Of_Measure__c);
                    iter.List_Price__c = listPriceMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.Sell_Unit_Of_Measure__c);
                    iter.Discount__c = discountMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.Sell_Unit_Of_Measure__c);
                    iter.active__c = productActiveMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.Sell_Unit_Of_Measure__c);
                    quoteLineLst.add(iter);
            	}        
            }
        }
        if(!quoteLineLst.isEmpty()){
            try{
                update quoteLineLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
    }

    public void finish(Database.BatchableContext context) {
        List<Quote> finalUpdateLst = new List<Quote>();
        //Added  Name, OwnerId as a part of NCPSL-22938
        for(Quote iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c, Name, OwnerId FROM Quote WHERE Id = :qutId]){
            iter.Pricing_Status__c = 'Completed';
            iter.Batch_Executed__c = false;
            finalUpdateLst.add(iter);
            
            //Added this as a part of NCPSL-22938
            // Send notification
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has been successfully updated on Quote - ' + iter.Name);
                notification.setTitle('Pricing Update');
                notification.setSenderId(UserInfo.getUserId()); // Sender is the current user
                notification.setNotificationTypeId(typeId);
                notification.setTargetId(iter.id);
                notification.send(new Set<String> {iter.OwnerId}); // Send to Quote owner
                System.debug('Notification sent successfully.');
            } catch (Exception e) {
                System.debug('Error sending notification: ' + e.getMessage());
            }
            //Ended this as a part of NCPSL-22938
        }
        try{
            update finalUpdateLst;
        }
        catch(Exception e){
            system.debug('<<finsih>>'+e.getmessage());
        }
        // call delete batch for this qutId from here
    }
}