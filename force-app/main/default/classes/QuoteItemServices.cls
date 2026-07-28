/*
 * @Author          Vinod Puvvada
 * @Date Created    29/2/2020
 * @Requirement     MVP+ Sprint 1
 * @Description     This Method will create Quote Items as per Basket choosen by the end user.
 *                  Updated to cascade the ownership status on Quote Line Items from Basket Product selected:NCPSL-13691
 */ 
public with sharing class QuoteItemServices {
    
    //Fetching the authorized Record Types values from Custom Meta Data for FG/TA Types , where the baskets functionality should works.
    private static final NCP_Order_Quote_Type_Aggregator__mdt configuredTypes=[SELECT Id, DeveloperName, MasterLabel, FG_Record_Type__c, TA_Record_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Quote_Item_Services_Class'];
    
    public static void addChildsToBasketOrder(List<QuoteLineItem> updateQuoteItems) {
        //To Stop the Recurssive Process in trigger, changing the flag value to true
        Boolean_Order_Item.flag=true;
        
        
        Map<Id, set<Id>> qItemByBasket=new Map<Id, set<Id>>();
        Map<Id, set<String>> oBasketsMap=new Map<Id, set<String>>();
        set<String> compositeKeys = new set<String>();
        set<Id> oBaskIds=new set<Id>();
        set<Id> quoteIds = new set<Id>();
        set<Id> opportunityIds=new set<Id>();
        Map<Id, Quote> quoteByType =new Map<Id, Quote>();
        Map<Id, Id> quoteByOpportunity =new Map<Id, Id>();
        Map<Id,Id> quoteByRepAccounts= new Map<Id,Id>();
        set<String> PrBascodes=new set<String>();
        Map<Id,set<Id>> quoteByItem =new Map<Id,set<Id>>();
        Map<String,Decimal> childByQuantity= new Map<String,Decimal>();
        Map<String,String> childByOwnStatus= new Map<String,String>();
        Map<String,Boolean> childByOwnComped= new Map<String,Boolean>();//NCPSL-20155
        Map<String,String> oItemBySkus = new Map<String,String>();
        set<Id> allProdIds = new set<Id>();
        Map<Id,set<string>> oByBaskCodes = new Map<Id,set<string>>();
        Map<Id, set<String>> quoteIdBySKUS = new Map<Id, set<String>>();
        set<String> childSKUs = new set<String>();
        set<String> BasketSKUs =new set<String>();
        Map<String, set<String>> childsByBasket = new Map<String, set<String>>(); 
        Map<String, Decimal> baskByQuantity = new Map<String, Decimal>();
        List<String> AccSAPids= new List<String>();
        set<Id> pricebookids =new set<Id>();
        List<pricebook2> pbList =new List<pricebook2>();
        
        
        /* creating a Map of Quote Id by its corresponding Quote Items*/    
        for(QuoteLineItem daqaItem:updateQuoteItems)
        {
            quoteIds.add(daqaItem.QuoteId);
            allProdIds.add(daqaItem.Product2Id);
            if(!quoteByItem.containsKey(daqaItem.QuoteId))  
            {
                quoteByItem.put(daqaItem.QuoteId, new set<Id>{daqaItem.Id});
            }
            else
            {
                quoteByItem.get(daqaItem.QuoteId).add(daqaItem.id);
            }
            
        }

        
        //Alligning Product Id By Quote Item in a Map
        for(QuoteLineItem taQuote:updateQuoteItems)
        {
            
            if(!qItemByBasket.containsKey(taQuote.Id))  
            {
                qItemByBasket.put(taQuote.Id, new set<Id>{taQuote.Product2Id});
            }
            else
            {
                qItemByBasket.get(taQuote.Id).add(taQuote.Product2Id);
            }
            
        }

        //fetching all the Quote Ids and Opportunity Ids in a Map
        for(Quote daQuote:[SELECT OpportunityId, NCP_Quote_Error_Log__c,Representative_Account__c,Pricebook2Id,RecordType_Name__c,RecordTypeId, Id FROM Quote where id in:quoteIds ] )
        {
            opportunityIds.add(daQuote.OpportunityId);
            quoteByType.put(daQuote.Id, daQuote);
            quoteByOpportunity.put(daQuote.Id, daQuote.OpportunityId);
            pricebookids.add(daQuote.Pricebook2Id);
            if(daQuote.Representative_Account__c != null )
            {
                quoteByRepAccounts.put(daQuote.Id, daQuote.Representative_Account__c);
            }
        }
            
        // Representative Accounts   
        Map<Id,Account> repAccs= new Map<Id,Account>([select Id,Name, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c FROM Account WHERE Id IN: quoteByRepAccounts.Values()]);
                
        Map<Id,pricebook2> pbMap=new Map<Id,pricebook2> ([select id,Account_DistributionChannel_ExtID__c from pricebook2 where Id IN:pricebookids]);
        
          for(pricebook2 pb :pbMap.values())
            {   
                if(pb.Account_DistributionChannel_ExtID__c!=NULL){
                AccSAPids.add(pb.Account_DistributionChannel_ExtID__c.split('\\+')[0]);
                }
            }
        //fetching all required Accounts through Soql query
        Map<Id, Opportunity> opps = new Map<Id, Opportunity>([Select Id, AccountId,Account_Type__c, Account_Name_Apex__c,Account.SAP_Ext_Id__c,Account.Pricebook_FinishedGoods__c,Account.Pricebook_TradeAssets__c from Opportunity where Id in :opportunityIds]);        
        List<Opportunity> acountsFromOppIds = opps.Values();
        
        
        List<Account> accountsList=new List<Account>([Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where SAP_Ext_Id__c in :AccSAPids]);

        
        // Get Basket Records Data
        Map<Id, Product2> allBasketRecs =  BasketChildMapCustomMetaData.getBasketRecords( allProdIds );
        
        //Aligning all the Basket Codes with qItem Id
        if(!allBasketRecs.isEmpty())
        {
            for(Id qItemId:qItemByBasket.keySet())
            {
                for(Product2 daProduct : allBasketRecs.values()) 
                {
                    if(qItemByBasket.get(qItemId).contains(daProduct.Id))
                    {
                        if( oBasketsMap.containsKey(qItemId))
                        {
                            oBasketsMap.get(qItemId).add( daProduct.SAP_Ext_Id__c );
                        }else
                        {
                            oBasketsMap.put( qItemId, new set<String>{ daProduct.SAP_Ext_Id__c }  );
                        }
                    }
                }
            } 
		
            //Aligning  Basketcodes by quote Id
            for(Id ordId :quoteIds )
            {
                for(Id oitem: quoteByItem.get(ordId)){
                    if(oBasketsMap.containsKey(oitem))
                    {
                        if(!oByBaskCodes.containsKey(ordId))  
                        {
                            oByBaskCodes.put(ordId, oBasketsMap.get(oitem));
                        }
                        else
                        {
                            oByBaskCodes.get(ordId).addAll(oBasketsMap.get(oitem));
                        } 
                    }
                }
            }
        }   
        /*********Now need to fetch the Baskets child SkUs from Custom Meta Data */
        if(!allBasketRecs.isEmpty())
        {	
            BasketChildMapCustomMetaData.BasketMapping bClassMap;
            bClassMap =BasketChildMapCustomMetaData.createBasketChildMap( allBasketRecs.keyset() );
            childsByBasket = bClassMap.baskBySkus;
            baskByQuantity = bClassMap.baskByQuantities;
            
        }   
            if(!childsByBasket.isEmpty())
            {
                //Making the Map to quote By Quantity for each Child Record
                Map<String,Decimal> oItemByBasSku= new Map<String,Decimal>();
                //NCPSL-20155: Map to add Comped flag for each child record
                Map<String,Boolean> oItemBySkusComped = new Map<String,Boolean>();
                for(QuoteLineItem oItem:updateQuoteItems)
                {
                   oItemByBasSku.put(oItem.SKU__C,oItem.Quantity);
                    //NCPSL-20155
                    oItemBySkusComped.put(oItem.SKU__C,oItem.Comped__c);
                }
                //NCPSL-13691: Map to add ownership status for each child record
                oItemBySkus = new Map<String,String>();
                for(QuoteLineItem ownershipItem:updateQuoteItems)
                {
                   oItemBySkus.put(ownershipItem.SKU__C,ownershipItem.Ownership_Status__c);
                }
                /*** Calculating the Quantity for each Quote Item SKU ***/           
                for(String basKey:childsByBasket.keySet())
                {
                    if(childsByBasket.get(basKey).size()>0 )
                    {
                        for(String s: childsByBasket.get(basKey))
                        {
                            String compKey = s+'+'+basKey;
                            Decimal bInput = ((oItemByBasSku.get(basKey) ) * (baskByQuantity.get(compKey)));
                            if( childByQuantity.containsKey(s)){
                                childByQuantity.put(s,childByQuantity.get(s)+bInput);
                            }else{
                                childByQuantity.put(s,bInput);
                            }
                            if( childByOwnStatus.containsKey(s)){
                                childByOwnStatus.put(s,childByOwnStatus.get(s));
                            }else{
                                childByOwnStatus.put(s,oItemBySkus.get(basKey));
                            }
                            //NCPSL-20155
                            if( childByOwnComped.containsKey(s)){
                                childByOwnComped.put(s,childByOwnComped.get(s));
                            }else{
                                childByOwnComped.put(s,oItemBySkusComped.get(basKey));
                            }
                        }
                    }
                }
            }
            
            if(!childsByBasket.isEmpty())
            {
                /*** Generates Map of Quote Id and its respective child skus ***/
                for(Id quoteId: quoteIds)
                {
                    for(String s:oByBaskCodes.get(quoteId))
                    {
                        if(childsByBasket.containsKey(s))
                        {
                            childSKUs.addAll(childsByBasket.get(s));
                            if(quoteIdBySKUS.get(quoteId) == null)  
                            {
                                set<String> Baskcodes = new set<String>();
                                Baskcodes.addAll(childsByBasket.get(s));
                                quoteIdBySKUS.put(quoteId,Baskcodes);
                            }
                            else
                            {
                                set<String> Baskcodes = quoteIdBySKUS.get(quoteId);
                                Baskcodes.addAll(childsByBasket.get(s));
                                quoteIdBySKUS.put(quoteId,Baskcodes);
                            } 
                        }
                    }
                }
                
                       
                
                /***Generate the Composite Keys for all the skus ***/
                
                for(Id quoteId:quoteIds)
                {
                    set<String> subsetKeys =new set<String>();
                    if(quoteByType.get(quoteId)!=null && quoteIdBySKUS.get(quoteId).size()>0 && opps.get(quoteByOpportunity.get(quoteId))!=null && quoteByOpportunity.get(quoteId)!=null)
                    {
                        //subsetKeys=Generic_Pricing_Helper.generateCompositeKeyQuote(quoteByType.get(quoteId), quoteIdBySKUS.get(quoteId), acountsFromOppIds, repAccs,null,true);
                        subsetKeys=Generic_Pricing_Helper.generateCompositeKeyQuote(quoteByType.get(quoteId), quoteIdBySKUS.get(quoteId),accountsList, repAccs,null,true);

                        compositeKeys.addAll(subsetKeys);
                    } 
                }
            }   
            Map<String, PriceBookEntry> pbes = new Map<String, PriceBookEntry>();
            if(!compositeKeys.isEmpty())
            {
                for(PriceBookEntry pbe : [select Id,UnitPrice, Account_DisChan_Product2_ExtID__c from PriceBookEntry where Account_DisChan_Product2_ExtID__c in :compositeKeys and IsActive = true])
                {
                    pbes.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
                }
                
                
                
                for(Id quoteId : quoteIds) 
                {
                    try 
                    {
                        createQuoteLineItems(pbes, opps.get(quoteByOpportunity.get(quoteId)), quoteByType.get(quoteId) , quoteIdBySKUS.get(quoteId),childByQuantity,childByOwnStatus,childByOwnComped, repAccs,pbMap);
                        
                    }
                    catch(Exception e)
                    {
                        System.debug('*** Exception in QuoteItemServices Class ' + e.getMessage());
                    }
                }
            }
            try
            {
                delete [select id from QuoteLineItem where id in:oBasketsMap.keyset()];
            }
            catch(Exception e){
                System.debug('*** Exception in QuoteItemServices Class  ' + e.getMessage());
            }
        
       
     }
    
    /* To create Quote Line Items using Child Records which can taken from Custom Meta Data Type Records */
    public static void createQuoteLineItems(Map<String, PriceBookEntry> pbes, Opportunity daOpportunity, Quote daQuote, set<String> quoteItems, Map<String, Decimal> childByQuantity, Map<String, String> childByOwnStatus, Map<String, Boolean> childByOwnComped, Map<Id,Account> repAccs,Map<Id,Pricebook2> pbMap) {
		
        String errorMessage = '';
        Id pricebookId;
        pricebook2 pb;
        List<QuoteLineItem> itemsToInsert = new List<QuoteLineItem>();
        
        String formattedOrderType = '';
        if(configuredTypes.FG_Record_Type__c.containsIgnoreCase(daQuote.RecordType_Name__c)) {
            formattedOrderType = 'FG';
        }
        else if(configuredTypes.TA_Record_Type__c.containsIgnoreCase(daQuote.RecordType_Name__c)){
            formattedOrderType = 'TA';
        }
        // this should not happen but just in case.
        if(quoteItems == null || quoteItems.size() < 1) {
            errorMessage += '<p>'+ System.label.Error_No_Items_in_the_Basket +'</p>'; //Updated as a part of NCPSL-24844
        } 
         if( daQuote.Representative_Account__c == null){ 
             string AccDistExtId= pbMap.get(daQuote.pricebook2Id).Account_DistributionChannel_ExtID__c;
             string AccSapId= AccDistExtId.Split('\\+')[0];                          

            for(String daItem : quoteItems) {

                PriceBookEntry pbe = pbes.get((AccSapId + '+' + formattedOrderType + '+' + daItem));
                if(pbe != null) {
                   QuoteLineItem newItem = new QuoteLineItem(QuoteId = daQuote.id, PriceBookEntryId = pbe.id,UnitPrice=pbe.UnitPrice,Quantity = childByQuantity.get(daItem), Ownership_Status__c = childByOwnStatus.get(daItem), Comped__c =childByOwnComped.get(daItem));
                    
                    itemsToInsert.add(newItem);
                }
                else {
                    errorMessage += '<b>'+daItem+'</b>' + ', ';
                }
            }
         }else{
             for(String daItem : quoteItems) {

                PriceBookEntry pbe = pbes.get(repAccs.get(daQuote.Representative_Account__c).SAP_Ext_Id__c  + '+' + formattedOrderType + '+' + daItem);
                 system.debug('###pbe'+pbe.id);
                 system.debug('###sapid'+repAccs.get(daQuote.Representative_Account__c).SAP_Ext_Id__c);
                if(pbe != null) {
                    QuoteLineItem newItem = new QuoteLineItem(QuoteId = daQuote.id, PriceBookEntryId = pbe.id,UnitPrice=pbe.UnitPrice,Quantity = childByQuantity.get(daItem), Ownership_Status__c = childByOwnStatus.get(daItem),Comped__c = childByOwnComped.get(daItem));
                    
                    itemsToInsert.add(newItem);
                }
                else {
                  errorMessage +=  '<b>'+daItem+'</b>' + ', '; 
                }
            }
         }
        system.debug('itemsToInsert'+itemsToInsert);
         if(errorMessage.containsIgnoreCase(',')){
          errorMessage = errorMessage.mid(0, errorMessage.length() -2) ;
    	}
        try {
            insert itemsToInsert;

        }
        catch(Exception e) {
            errorMessage += System.label.Error_Fail_insert_QLI + e.getMessage(); //Updated as a part of NCPSL-24844
        }
        if(!String.isBlank(errorMessage)) {
            if(daQuote.NCP_Quote_Error_Log__c == null){
                daQuote.NCP_Quote_Error_Log__c='';
            }
			String oldLog=daQuote.NCP_Quote_Error_Log__c;

            if(oldLog.containsIgnoreCase(System.label.Error_Failed_to_add_Products) && !oldLog.containsIgnoreCase('Exception') && !oldLog.containsIgnoreCase('Error')){
                daQuote.NCP_Quote_Error_Log__c = oldLog+', '+ errorMessage;
            }else if(errorMessage.containsIgnoreCase(System.label.Error_Fail_insert_QLI)){ //Updated as a part of NCPSL-24844
                daQuote.NCP_Quote_Error_Log__c =oldLog+errorMessage;
            }else{
				daQuote.NCP_Quote_Error_Log__c =oldLog+System.label.Error_Log_for_PB + errorMessage;
            }
            update daQuote;

        }

    }
        
}