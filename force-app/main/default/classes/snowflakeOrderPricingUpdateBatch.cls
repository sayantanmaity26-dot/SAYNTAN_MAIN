/**
*    @author :  Cognizant Technology solutions  
*    @description : This batch class is used to update Pricing on Order product from pricing staging table
*	 @lastmodified : 04/15/2025
*/
public class snowflakeOrderPricingUpdateBatch implements Database.Batchable<SObject> {
    List<String> ordId;
    public snowflakeOrderPricingUpdateBatch(List<String> orderId) {
        this.ordId = orderId;
    }

   
    public Database.QueryLocator start(Database.BatchableContext context) {
        String ordType;
        Order ordRec = [SELECT Id,Type FROM Order WHERE Id =:ordId LIMIT 1 ];
        
        if(ordRec.Type.contains('Finished_Goods')){
            ordType =  'FG';
        }else{
            ordType = 'TA';
        }
        
        return Database.getQueryLocator([SELECT AccountSAPId__c, Active__c, Object_Id__c,Id, Sell_Unit_Of_Measure__c,Material_Number__c,Unit_Price__c,Discount__c,Base_Price__c  FROM PricingStaging__c WHERE Object_Id__c = :ordId AND Material_Type__c =:ordType  ]);
    }
    public void execute(Database.BatchableContext context, List<PricingStaging__c> scope) {
       
        system.debug('<<scope>>'+scope);
        Map<String,Decimal> unitPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> listPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> discountMap = new Map<String,Decimal>();
        Map<String,Boolean> productActiveMap = new Map<String,Boolean>();
        Map<String,String> productCodeMap = new Map<String,String>();
        List<OrderItem> OrderLineLst = new List<OrderItem>();
        List<Order> ordLst = new List<Order>();
        for(PricingStaging__c iter : scope){
            unitPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c, iter.Unit_Price__c); 
            listPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Base_Price__c);
            discountMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Discount__c);
            productActiveMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Active__c);
            productCodeMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Material_Number__c);
        }
        for(Order iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c FROM Order WHERE Id = :ordId]){
            iter.Batch_Executed__c = true;
            ordLst.add(iter);
        }
        
        if(!ordLst.isEmpty()){
            try{
                update ordLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
        for(OrderItem iter : [SELECT Id,unitPrice,List_Price__c,Discount__c,active__c,Product2.SAP_Ext_Id__c,UoM__c FROM OrderItem WHERE OrderId = :ordId]){
            if(iter.Product2.SAP_Ext_Id__c !=null && iter.UoM__c !=null){
                    if(iter.Product2.SAP_Ext_Id__c == productCodeMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.UoM__c)){
                    iter.unitPrice = unitPriceMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.UoM__c);
                    iter.List_Price__c = listPriceMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.UoM__c);
                    iter.Discount__c = discountMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.UoM__c);
                    iter.active__c = productActiveMap.get(iter.Product2.SAP_Ext_Id__c+'-'+iter.UoM__c);
                    OrderLineLst.add(iter);
            	}   
            }
        }
        
        if(!OrderLineLst.isEmpty()){
            try{
                update OrderLineLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
    }

    public void finish(Database.BatchableContext context) {
        List<Order> finalUpdateLst = new List<Order>();
        //Added OwnerId,Order_Number__c as a part of NCPSL-22938
        for(Order iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c,OwnerId,Order_Number__c FROM Order WHERE Id = :ordId]){
            iter.Pricing_Status__c = 'Completed';
            iter.Batch_Executed__c = false;
            finalUpdateLst.add(iter);
            
            //Added this as a part of NCPSL-22938
            // Send notification
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has been successfully updated on Order - ' + iter.Order_Number__c);
                notification.setTitle('Pricing Update');
                notification.setSenderId(UserInfo.getUserId()); // Sender is the current user
                notification.setNotificationTypeId(typeId);
                notification.setTargetId(iter.id);
                notification.send(new Set<String> {iter.OwnerId}); // Send to Opportunity owner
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
        // call delete batch for this ordId from here
        
    }
}