/**
*    @author :  Cognizant Technology solutions  
*    @description : This batch class is used to update Pricing on Opportunity product from snowflake pricing staging table.
*	 @lastmodified : 04/15/2025
*/
public class snowflakePricingUpdateBatch implements Database.Batchable<SObject> {
    List<String> OppId;
    public snowflakePricingUpdateBatch(List<String> opportunityId) {
        this.OppId = opportunityId;
    }

   	public Database.QueryLocator start(Database.BatchableContext context) {
        
        return Database.getQueryLocator([SELECT AccountSAPId__c, Active__c, Object_Id__c,Id, Sell_Unit_Of_Measure__c,Material_Number__c,Unit_Price__c,Base_Price__c,Discount__c  FROM PricingStaging__c WHERE Object_Id__c = :OppId  ]);
    }
    public void execute(Database.BatchableContext context, List<PricingStaging__c> scope) {
       
        Map<String,Decimal> unitPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> listPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> discountMap = new Map<String,Decimal>();
        Map<String,Boolean> productActiveMap = new Map<String,Boolean>();
        Map<String,String> productCodeMap = new Map<String,String>();
        List<OpportunityLineItem> oppLineLst = new List<OpportunityLineItem>();
        List<Opportunity> oppLst = new List<Opportunity>();
        for(PricingStaging__c iter : scope){
            unitPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c, iter.Unit_Price__c); 
            listPriceMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Base_Price__c);
            discountMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Discount__c);
            productActiveMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Active__c);
            productCodeMap.put(iter.Material_Number__c+'-'+iter.Sell_Unit_Of_Measure__c,iter.Material_Number__c);
        }
        for(Opportunity iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c FROM Opportunity WHERE Id = :OppId]){
            iter.Batch_Executed__c = true;
            oppLst.add(iter);
        }
        if(!oppLst.isEmpty()){
            try{
                update oppLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
        for(OpportunityLineItem iter : [SELECT Id,unitPrice,List_Price__c,Discount__c,active__c,ProductCode,Sell_Unit_of_Measure__c FROM OpportunityLineItem WHERE OpportunityId = :OppId]){
            if(iter.ProductCode !=null && iter.Sell_Unit_of_Measure__c !=null){
                    if(iter.ProductCode == productCodeMap.get(iter.ProductCode+'-'+iter.Sell_Unit_of_Measure__c)){
                    iter.unitPrice = unitPriceMap.get(iter.ProductCode+'-'+iter.Sell_Unit_of_Measure__c);
                    iter.List_Price__c = listPriceMap.get(iter.ProductCode+'-'+iter.Sell_Unit_of_Measure__c);
                    iter.Discount__c = discountMap.get(iter.ProductCode+'-'+iter.Sell_Unit_of_Measure__c);
                    iter.active__c = productActiveMap.get(iter.ProductCode+'-'+iter.Sell_Unit_of_Measure__c);
                    oppLineLst.add(iter);
            	}
            }
        }
        
        if(!oppLineLst.isEmpty()){
            try{
                update oppLineLst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
        
    }

    public void finish(Database.BatchableContext context) {
        List<Opportunity> finalUpdateLst = new List<Opportunity>();
        //Added Name, OwnerId as a part of NCPSL-22938
        for(Opportunity iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c, Name, OwnerId FROM Opportunity WHERE Id = :OppId]){
            iter.Pricing_Status__c = 'Completed'; 
            iter.Batch_Executed__c = false;
            finalUpdateLst.add(iter);

            //Added this as a part of NCPSL-22938
            // Send notification
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has been successfully updated on Opportunity - ' + iter.Name);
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
        // call delete batch for this OppId from here
    }
}