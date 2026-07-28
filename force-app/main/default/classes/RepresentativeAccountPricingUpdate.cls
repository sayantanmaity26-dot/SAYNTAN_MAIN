public WITH SHARING class RepresentativeAccountPricingUpdate implements Database.Batchable<SObject> {
    /**
*    @author :  Cognizant Technology solutions  
*    @description : Batch to upsert Pricebook entries for representative Accounts pricing details
*	 @lastmodified : Apr 23, 2025
*/
    List<String> accId;
    public RepresentativeAccountPricingUpdate(List<String> acctId) {
        this.accId = acctId;
    }
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([SELECT AccountSAPId__c, Active__c,Object_Id__c,Id, Sell_Unit_Of_Measure__c,Material_Number__c,Unit_Price__c,Base_Price__c,Discount__c,Material_Type__c  FROM PricingStaging__c WHERE Object_Id__c IN :accId]);
    }
    public void execute(Database.BatchableContext context, List<PricingStaging__c> scope) {
        
        system.debug('<<scope>>'+scope.size());
        Map<String,Decimal> unitPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> listPriceMap = new Map<String,Decimal>();
        Map<String,Decimal> discountMap = new Map<String,Decimal>();
        Map<String,String> materialType = new Map<String,String>();
        Map<String,Boolean> productActiveMap = new Map<String,Boolean>();
        Map<String,String> productCodeMap = new Map<String,String>();
        Map<String,String> mapSellUnitOfMeasure = new Map<String,String>();
        Map<String,String> accSAP = new Map<String,String>();
        List<Account> acclst = new List<Account>();
        
        for(Account iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c FROM Account WHERE Id IN :accId]){
             system.debug('<<Batch_Executed__c>>'+iter.Batch_Executed__c);
            iter.Batch_Executed__c = true;
            
            acclst.add(iter);
        }
        system.debug('<<accLst>>'+acclst);
        if(!acclst.isEmpty()){
            try{
                update acclst;
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        Set<String> sourcePricebookIds = new Set<String>();
        
        for(Account acc : [Select Pricebook_FinishedGoods__c,Pricebook_TradeAssets__c from account where id in:accId ]){
            sourcePricebookIds.add(acc.Pricebook_FinishedGoods__c);
            sourcePricebookIds.add(acc.Pricebook_TradeAssets__c);
        }
        List<PriceBookEntry> pbeListNew = new List<Pricebookentry>(); 
        List<PriceBookEntry> pbeListupdate = new List<Pricebookentry>(); 
        Map<String, Pricebookentry> pricebookmap  = new Map<String, pricebookentry>();
        Map<String,id> mappricebookid = new Map<String,id>();
        Map<String,id> mappriceprodid = new Map<String,id>();
        Set<String> accDistExtId = new Set<String>();
        Set<String> prodCodes = new Set<String>();
        system.debug('sourcePricebookIds'+sourcePricebookIds);
        // List<PriceBookEntry> pbeList = [Select unitPrice,Base_Price__c,Percent__c,IsActive,product2.name, product2.ProductCode,Product2.SAP_Ext_Id__c,Sales_UnitOfMeasure__c from pricebookentry where pricebook2.Id IN:sourcePricebookIds];
        
        
        if(sourcePricebookIds != null){
            for(PriceBookEntry pbookentry : [Select unitPrice,Base_Price__c,Percent__c,IsActive,product2.name, product2.ProductCode,Product2.SAP_Ext_Id__c,Sales_UnitOfMeasure__c,pricebook2id,Account_DisChan_Product2_ExtID__c from pricebookentry where pricebook2.Id IN:sourcePricebookIds] ){
                system.debug('pbookentry'+pbookentry);
                if(pbookentry.Account_DisChan_Product2_ExtID__c != null){
                    String uniquekey = pbookentry.Account_DisChan_Product2_ExtID__c.substring(0,9) +'+'+ pbookentry.product2.ProductCode;
                    if(pbookentry.Account_DisChan_Product2_ExtID__c != null){
                        pricebookmap.put(pbookentry.Account_DisChan_Product2_ExtID__c,pbookentry);}
                    mappricebookid.put(uniquekey,pbookentry.Pricebook2Id);
                    mappriceprodid.put(uniquekey,pbookentry.Product2Id);
                }
                system.debug('pricebookmap'+pricebookmap.size());
                
            }
        }
        for(PricingStaging__c iter : scope){
            unitPriceMap.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c, iter.Unit_Price__c); 
            system.debug('unitPriceMap-->'+unitPriceMap);
            listPriceMap.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Base_Price__c);
            discountMap.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Discount__c);
            productActiveMap.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Active__c);
            productCodeMap.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Material_Number__c);
            accSAP.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.AccountSAPId__c);
            accDistExtId.add(iter.AccountSAPId__c+'+'+iter.Material_Type__c);
            prodCodes.add(iter.Material_Number__c);
            mapSellUnitOfMeasure.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Sell_Unit_Of_Measure__c);
            materialType.put(iter.AccountSAPId__c+'-'+iter.Material_Number__c,iter.Material_Type__c);
        }
        system.debug('pricebookmap.KeySet()-->'+pricebookmap.KeySet());
        map<String, Id> pBookId = new Map<String, Id>();
        for(pricebook2 pbook : [Select id,Account_DistributionChannel_ExtID__c from pricebook2 where Account_DistributionChannel_ExtID__c In:accDistExtId]){
            pBookId.put(pbook.Account_DistributionChannel_ExtID__c,pbook.id);
        }
        map<String, Id> prodId = new Map<String, Id>();
        for(product2 prod: [Select id,productcode from product2 where productcode IN:prodCodes]){
            prodId.put(prod.productcode,prod.id);
        }
        system.debug('productCodeMap-->'+productCodeMap);
        for(String iter : productCodeMap.KeySet()){
            if(pricebookmap.containsKey(accSAP.get(iter)+'+'+materialType.get(iter)+'+'+productCodeMap.get(iter))){
                system.debug('if-->');
                pricebookentry pbe = pricebookmap.get(accSAP.get(iter)+'+'+materialType.get(iter)+'+'+productCodeMap.get(iter));
                if(unitPriceMap.get(iter)!=null){
                    pbe.UnitPrice = unitPriceMap.get(iter);}
                pbe.Base_Price__c = listPriceMap.get(iter);
                pbe.Percent__c = discountMap.get(iter);
                pbe.Sales_UnitOfMeasure__c = mapSellUnitOfMeasure.get(iter);
                //Added as part of INC22854690
                pbe.IsActive=productActiveMap.get(iter);
            
                pbeListupdate.add(pbe);
            }
            else{
                system.debug('else-->');
                if(materialType.get(iter) =='TA'){
                    pricebookentry pbe = new pricebookentry(
                        UnitPrice = unitPriceMap.get(iter),
                        Base_Price__c = listPriceMap.get(iter),
                        Percent__c = discountMap.get(iter),
                        pricebook2id  = pBookId.get(accSAP.get(iter)+'+'+materialType.get(iter)),
                        product2id = prodId.get(productCodeMap.get(iter)),
                        Sales_UnitOfMeasure__c = mapSellUnitOfMeasure.get(iter),
                        Account_DisChan_Product2_ExtID__c = accSAP.get(iter)+'+'+materialType.get(iter)+'+'+productCodeMap.get(iter),
                         //Added as part of INC22854690
                        IsActive=productActiveMap.get(iter)
                        
                    );
                    pbeListNew.add(pbe);
                }
                else if(materialType.get(iter) =='FG'){
                    pricebookentry pbe = new pricebookentry(
                        UnitPrice = unitPriceMap.get(iter),
                        Base_Price__c = listPriceMap.get(iter),
                        Percent__c = discountMap.get(iter),
                        pricebook2id  = pBookId.get(accSAP.get(iter)+'+'+materialType.get(iter)),
                        product2id = prodId.get(productCodeMap.get(iter)),
                        Account_DisChan_Product2_ExtID__c = accSAP.get(iter)+'+'+materialType.get(iter)+'+'+productCodeMap.get(iter),
                         //Added as part of INC22854690
                        IsActive=productActiveMap.get(iter)
                    );
                    pbeListNew.add(pbe);
                }
                
            }
        }
        
        if(!pbeListupdate.isEmpty()){
            try{
                List<Database.SaveResult> results = Database.update (pbeListupdate,false);
                for (Database.SaveResult sr : results) {
                    if (sr.isSuccess()) {
                        // Operation was successful, so get the ID of the record that was processed
                        System.debug('Successfully updated account. Account ID: ' + sr.getId());
                    }
                    else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('The following error has occurred.');                    
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            System.debug('Account fields that affected this error: ' + err.getFields());
                        }
                    }}
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        if(!pbeListNew.isEmpty()){
            system.debug('pbeListNew-->'+pbeListNew);
            try{
                List<Database.SaveResult> results = Database.insert (pbeListNew,false);
                for (Database.SaveResult sr : results) {
                    if (sr.isSuccess()) {
                        // Operation was successful, so get the ID of the record that was processed
                        System.debug('Successfully inserted account. Account ID: ' + sr.getId());
                    }
                    else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('The following error has occurred.');                    
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            System.debug('Account fields that affected this error: ' + err.getFields());
                        }
                    }}
            }
            catch(Exception e){
                system.debug('Error'+e.getmessage());
            }
        }
        
    }
    
    public void finish(Database.BatchableContext context) {
        List<Account> finalUpdateLst = new List<Account>();
        // As part of NCPSL-22982 Adding Name,SAP_Ext_ID__c Fields for the notification of Pricing Status
        for(Account iter : [SELECT Id,Pricing_Status__c,Batch_Executed__c,Pricing_update_button_click_userid__c,Name,SAP_Ext_ID__c FROM Account WHERE Id = :accId]){ 
            iter.Pricing_Status__c = 'Completed';
            iter.Batch_Executed__c = false;
            System.debug('Pricing status-'+iter.Pricing_Status__c);
            finalUpdateLst.add(iter);
            
            Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setBody('Pricing has been successfully updated on Account ' + iter.SAP_Ext_ID__c + ' - ' + iter.Name + '.'); // As part of NCPSL-22982 Adding for the notification of Pricing Status
            notification.setTitle('Pricing Update');
            notification.setSenderId(iter.Pricing_update_button_click_userid__c);
            notification.setNotificationTypeId(typeId );
            notification.setTargetId(iter.id); // target object id
            notification.send(new Set<String> {iter.Pricing_update_button_click_userid__c }); // target user id.
            System.debug('Notification sent successfully.');
        }
        try{
            update finalUpdateLst;
        }
        catch(Exception e){
            system.debug('<<finsih>>'+e.getmessage());
        }
        system.debug('Final update list size: ' + finalUpdateLst.size());
        
        for (Account acc : finalUpdateLst) {
            
            system.debug('Account updated: ' + acc.Id + ', Pricing Status: ' + acc.Pricing_Status__c);
            
        }       
        // call delete batch for this qutId from here
    }
    
}