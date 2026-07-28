/*
* @Author          Vinod Puvvada
* @Date Created    17 th March , 2020
* @Date Modified   9th April,2020 NCPSL-7858
* @Requirement     NCPSL-1912 Dynamically Create PriceBookEntry if not found in Salesforce
* Description      This method will automatically create Pricebook Entrys records for Order Products, if and only if the Product does not have any 
*                  corresponding Pricebook Entry
*/ 
public without sharing class ItemServices {    
    
    //Fetching the authorized Order Types values from Custom Meta Data for FG/TA Types , where the baskets functionality should works.
    public static final NCP_Order_Quote_Type_Aggregator__mdt configuredTypes=[SELECT Id, DeveloperName, MasterLabel, FG_Type__c, TA_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Order_Item_Services_Class'];
    public static List<Account> accountsList=new List<Account>();
    public static Boolean isInsertFlag = false;
    public ItemServices(){
        //Empty Constructor
    }   
    
    public static void addOrderProductsFromSAPItems(List<OrderItem> newOrderItems , String triggerContext){
        try{
            Map<Id,Order> Orders;
            set<Id> orderIds =new set<Id>();
            set<Id> accIds= new set<Id>();
            List<OrderItem> validItems =new List<OrderItem>();
            set<String> overridedSKus =new set<String>();
            set<String> overridedSKusTemp =new set<String>();
            set<Id> overridedItems= new set<Id>();
            Map<Id,set<String>> orderBySKUs =new Map<Id,set<String>>();
            Set<String> compositeKeys = new Set<String>();
            set<String> subsetKeys =new set<String>();
            set<Id> prodIds =new set<Id>();
            Map<String, PriceBookEntry> pbes = new Map<String, PriceBookEntry>();
            Map<String, PriceBookEntry> daPbMap = new Map<String, PriceBookEntry>();
            Map<String,Id> overrideProdMap = new Map<String,Id>();
            List<Product2> overrideProds = new List<Product2>();
            List<String> AccSAPids= new List<String>();
            set<Id> pricebookids =new set<Id>();
            List<pricebook2> pbList =new List<pricebook2>();
             Product2 newProduct;
            /* Make a collection of Map of Orders and its Corresponding Product SKUs */
           // Collect product and order IDs
for (OrderItem o : newOrderItems) {
 
    // Add the OrderId to the set
    orderIds.add(o.OrderId);
     newProduct = [SELECT Id FROM Product2 WHERE ProductCode = :o.Override__c LIMIT 1];

    // If Override__c is not null, assign a new Product2Id
    if (o.Override__c != null) {
      // Add the override SKU to the temp list
        overridedSKusTemp.add(o.Override__c);
    } else {
        // If Override__c is null, proceed with normal logic to add Product2Id
        prodIds.add(o.Product2Id);
    }
}
 


            if(overridedSKusTemp != null){
                overrideProds =[SELECT Id, SAP_Ext_Id__c
                                FROM Product2
                                WHERE SAP_Ext_Id__c in :overridedSKusTemp] ;  
            }
            
            if(overrideProds != null){
                for(Product2 prod :overrideProds){
                    prodIds.add(prod.Id);
                    if(!overrideProdMap.containskey(prod.SAP_Ext_Id__c)){                        
                        overrideProdMap.put(prod.SAP_Ext_Id__c,prod.Id);
                    }
                }
            }                
            
            if(triggerContext == NCPConstants.trigger_Insert) { isInsertFlag = true; } //updated to constants as a part of NCPSL-24844
            
            
            Map<Id, Product2> pMap= new Map<Id, Product2>([select id, SAP_Ext_Id__c from Product2 where id in :prodIds]);
            
            /* Based the Label Value will identified the allowed order statuses */
            String filterkey=System.Label.ItemServices_Class_Order_Status;
            List<String> allKeys=filterkey.split(',');
            
            /*Taking all the Order Information from Order Ids */
            if(!orderIds.isEmpty() && !Test.isRunningTest()){
                Orders=new Map<Id, Order>([select id, type,Status,Pricebook2Id, Order_Error_Log__c, AccountId from Order where id in:orderIds AND Status NOT IN:allKeys]);
            }else{
                Orders=new Map<Id, Order>([select id, type,Status,Pricebook2Id, Order_Error_Log__c, AccountId from Order where id in:orderIds]);
            }
            
            /*Collecting all Account Data with the Account Ids */
            for(Id daOrder : Orders.keyset() ){
                //accIds.add(Orders.get(daOrder).AccountId);
                pricebookids.add(Orders.get(daOrder).Pricebook2Id);
                }
             Map<Id,pricebook2> pbMap=new Map<Id,pricebook2> ([select id,Account_DistributionChannel_ExtID__c from pricebook2 where Id IN:pricebookids]);
            
            
            for(pricebook2 pb :pbMap.values())
            {
                AccSAPids.add(pb.Account_DistributionChannel_ExtID__c.split('\\+')[0]);
            }
            
            /* Making a map of Order Items which having override value */
            for(OrderItem o:newOrderItems)
            {
                if(Orders.containsKey(o.OrderId)) {
                    Order ordRec= Orders.get(o.OrderId);
                    if(triggerContext == NCPConstants.trigger_Update && o.Override__c != null ) //updated to constants as a part of NCPSL-24844
                    {
                        overridedItems.add(o.Id);
                        overridedSKus.add(o.Override__c);
                    }
                }else{
                }
            }
           
            
            /*The below logic should be only for Insert Context in the Trigger */
            if(triggerContext==NCPConstants.trigger_Update||triggerContext==NCPConstants.trigger_Insert) {  //updated to constants as a part of NCPSL-24844
                
               //Map<Id, Account> accCollection = new Map<Id, Account>([Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Id in :accIds]);
                Map<Id, Account> accCollection = new Map<Id, Account>([Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where SAP_Ext_Id__c in :AccSAPids]);
                //accountsList = [Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Id in :accIds];
                accountsList = [Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where SAP_Ext_Id__c in :AccSAPids];

                for(OrderItem o:newOrderItems){
                    if(Orders.containsKey(o.OrderId)){
                        validItems.add(o);
                        newProduct = [SELECT Id FROM Product2 WHERE ProductCode = :o.Override__c LIMIT 1];

                        if(orderBySKUs.containsKey(o.OrderId))
                        {
                            orderBySKUs.get(o.OrderId).add(pMap.get(o.Product2Id).SAP_Ext_Id__c);
                        }
                        else{
                            set<String> daSkus= new set<String>(); 
                            if(o.Override__c != null){
                                daSkus.add(pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c);                                 
                            }
                            else{
                               daSkus.add(pMap.get(o.Product2Id).SAP_Ext_Id__c); 
                            }
                            
                            orderBySKUs.put(o.OrderId,daSkus);                            
                        }    
                    }
                }
                
                /*Creating the composite Key nased on the SKU of the Product and its corresponding Key fields(Order Type, Account Pricebook) */
                for(Id daOrderId : orderBySKUs.keyset()){
                    
                    subsetKeys=Generic_Pricing_Helper.generateCompositeKey(Orders.get(daOrderId).Type , orderBySKUs.get(daOrderId) , accountsList,true );
                    compositeKeys.addALL(subsetKeys);
                    subsetKeys.clear();
                }
                
                if(!compositeKeys.isEmpty()){
                    for(PriceBookEntry pbe : [select Id,UnitPrice,Pricebook2Id, Account_DisChan_Product2_ExtID__c from PriceBookEntry where Account_DisChan_Product2_ExtID__c in :compositeKeys ]){
                        pbes.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
                    }
                    
                    for(OrderItem o:newOrderItems){
                        if(Orders.containsKey(o.OrderId)){
                            
                            String ordType = Orders.get(o.OrderId).Type;
                            String formattedOrderType = '';
                            /*Added checking with custom meta data values for allowed order types */
                            if(configuredTypes.FG_Type__c.containsIgnoreCase(ordType)) {
                                formattedOrderType = NCPConstants.FG;
                            }
                            else if(configuredTypes.TA_Type__c.containsIgnoreCase(ordType)){
                                formattedOrderType = NCPConstants.TA;
                            } 
                            PriceBookEntry pbe;   
                            string AccDistExtId= pbMap.get(Orders.get(o.OrderId).pricebook2Id).Account_DistributionChannel_ExtID__c;
                            string AccSapId= AccDistExtId.Split('\\+')[0];  
                            newProduct = [SELECT Id FROM Product2 WHERE ProductCode = :o.Override__c LIMIT 1];

                            if(o.Override__c != null ){
                               // pbe = pbes.get((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c) + '+' + formattedOrderType + '+' + pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c); 
                                pbe = pbes.get(AccSapId + '+' + formattedOrderType + '+' + pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c); 

                            }else{   
                                //pbe = pbes.get((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c) + '+' + formattedOrderType + '+' + pMap.get(o.Product2Id).SAP_Ext_Id__c);
                                pbe = pbes.get(AccSapId + '+' + formattedOrderType + '+' + pMap.get(o.Product2Id).SAP_Ext_Id__c);
                            }
                            
                            if(pbe != null && o.Override__c == null) {
                                o.PricebookEntryId=pbe.Id;
                            }
                            else {
                                
                                PricebookEntry pbedata=null;
                                if(Test.isRunningTest()){
                                    pbedata=  [SELECT Pricebook2Id,UnitPrice,Product2Id, Id FROM PricebookEntry where  Pricebook2Id=:(Orders.get(o.OrderId).Pricebook2Id) AND Product2Id=:o.Product2Id  LIMIT 1];
                                }
                                if(pbedata ==null){
                                    if(o.Override__c != null){
                                        /*daPbMap.put((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c,new PriceBookEntry(isActive = false,UnitPrice =0.0,                                                         
                                                                                                                                                                                                                                Product2Id =overrideProdMap.get(o.Override__c),
                                                                                                                                                                                                                                Pricebook2Id = (Orders.get(o.OrderId).Pricebook2Id),
                                                                                                                                                                                                                           
                                                                                                                                                                                                                                Account_DisChan_Product2_ExtID__c=((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c)));*/
                                        if(!pbes.containsKey(AccSapId+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c)){    
                                        daPbMap.put(AccSapId+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c,new PriceBookEntry(isActive = false,UnitPrice =0.0,                                                         
                                                                                                                                                                                                                                                                                                                                                      Product2Id =overrideProdMap.get(o.Override__c),
                                                                                                                                                                                                                                Pricebook2Id = (Orders.get(o.OrderId).Pricebook2Id),
                                                                                                                                                                                                                                
                                                                                                                                                                      Account_DisChan_Product2_ExtID__c=(AccSapId+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c)));}
 
                                    }
                                    else{
                                       /* daPbMap.put((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c,new PriceBookEntry(isActive = false,UnitPrice =0.0,                                                         
                                                                                                                                                                                                          Product2Id = o.Product2Id,
                                                                                                                                                                                                          Pricebook2Id = (Orders.get(o.OrderId).Pricebook2Id),
                                                                                                                                                                                                          
                                                                                                                                                                                                          Account_DisChan_Product2_ExtID__c=((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c)));  */                                      
                                       daPbMap.put(AccSapId +'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c,new PriceBookEntry(isActive = false,UnitPrice =0.0,                                                        
                                                                                                                                                                                                          Product2Id = o.Product2Id,
                                                                                                                                                                                                          Pricebook2Id = (Orders.get(o.OrderId).Pricebook2Id),
                                                                                                                                                                                                          
                                                                                                                                                                                                          Account_DisChan_Product2_ExtID__c=(AccSapId+'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c)));                                    
                                    }                                                                                                                                                          
                                    }else{
                                    if(o.Override__c != null ){
                                       // daPbMap.put((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c,pbedata); 
                                       daPbMap.put(AccSapId+'+'+formattedOrderType+'+'+pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c,pbedata); 

                                    }
                                    else{
                                       // daPbMap.put((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c)+'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c,pbedata);    
                                          daPbMap.put(AccSapId +'+'+formattedOrderType+'+'+pMap.get(o.Product2Id).SAP_Ext_Id__c,pbedata);                                                         
                                                     
                                    }
                                    
                                }
                            } 
                        }
                    }   
                    
                    if ( (daPbMap != null) && !daPbMap.isEmpty() ) {
                        
                        Database.upsert( daPbMap.values(),PriceBookEntry.fields.Account_DisChan_Product2_ExtID__c, false );
                        
                    }
                    for(OrderItem o:newOrderItems){
                        if(Orders.containsKey(o.OrderId)){
                           newProduct = [SELECT Id FROM Product2 WHERE ProductCode = :o.Override__c LIMIT 1];

                            String ordType = Orders.get(o.OrderId).Type;
                            String formattedOrderType = '';
                            
                            /*Added checking with custom meta data values for allowed order types */
                            //updated to constants as a part of NCPSL-24844
                            if(configuredTypes.FG_Type__c.containsIgnoreCase(ordType)) {
                                formattedOrderType = NCPConstants.FG;
                            }
                            else if(configuredTypes.TA_Type__c.containsIgnoreCase(ordType)){
                                formattedOrderType = NCPConstants.TA;
                            }
                            string AccDistExtId= pbMap.get(Orders.get(o.OrderId).pricebook2Id).Account_DistributionChannel_ExtID__c;
                            string AccSapId= AccDistExtId.Split('\\+')[0];                          

                            PriceBookEntry pbe;
                            if(o.Override__c != null && o.Product2Id!=newProduct.id){
                                pbe = daPbMap.get(AccSapId + '+' + formattedOrderType + '+' + pMap.get(overrideProdMap.get(o.Override__c)).SAP_Ext_Id__c);

                            }
                            else{
                               // pbe = daPbMap.get((accCollection.get(Orders.get(o.OrderId).AccountId).SAP_Ext_Id__c) + '+' + formattedOrderType + '+' + pMap.get(o.Product2Id).SAP_Ext_Id__c);
                                pbe = daPbMap.get(AccSapId + '+' + formattedOrderType + '+' + pMap.get(o.Product2Id).SAP_Ext_Id__c);

                            }
                            
                            
                            if(pbe != null && o.Override__c == null) {
                                o.PricebookEntryId=pbe.Id;
                            }
                            
                        }
                        
                    }
                }
            }
              /* Calling the Future Method to Pass the Order Items which having override value for Trigger Update Context*/
            if(!overridedItems.isEmpty() ){
                //Using JSON.Serialize method we can convert the Order Map to Json
                String jsonStringOrders = json.serialize(Orders);
                ItemServices.cloneOverrideItems(overridedItems, overridedSKus, jsonStringOrders);
            }  
        }catch(Exception e){
        }
        
    }
    
    /**
*  Asynchronous method that deletes products with overrides and replaces them with new products.
*  @name           cloneOverrideItems
*  @param          overRideIds         Set of OrderItem IDs with override values
*  @param          overridedSKus       Set of overriding SKU strings taken from OrderItems
*  @param          jsonStringOrders    JSON string of Orders with overridden OrderItems
*  @since          2.0
*  @version        2.1
*/
 @future
    public static void cloneOverrideItems(Set<Id> overRideIds, Set<String> overridedSKus, String jsonStringOrders) {
        Map<Id, OrderItem> oldInstances =new Map<Id , OrderItem>();
        Map<Id,set<Id>> orderBYOItem =new Map<Id,set<Id>>();
        set<String> prodkeys =new set<String>();
        set<String> validKeys =new set<String>();
        Map<String, Product2> skuByProduct = new Map<String, Product2>();
        List<OrderItem> deleteItems =new List<OrderItem>();
        Map<String, OrderItem> itemBySFExtId = new Map<String, OrderItem>();
        Map<Id, Order> updateOrderMap = new Map<Id, Order>();
        try {
            //deserialize the JSON to the Order Map 
            Map<Id, Order> orderMap = (Map<Id, Order>)JSON.deserialize( jsonStringOrders, Map<Id, Order>.class );
            
            /* query and build map of Orders to overridden OrderItems */
            /* -- build dynamic query string using all fields on OrderItem object */
            String query = 'Select ' +
                String.escapeSingleQuotes( String.join( new List<String>( OrderItem.sObjectType.getDescribe().fields.getMap().keySet() ), ', ' ) ) +
                ' From OrderItem Where Id in :overRideIds';
            
            /* -- loop through query results and store mapped results */
            for ( OrderItem taOrder : Database.query(query) ) {
                oldInstances.put( taOrder.Id, taOrder );
                if ( orderBYOItem.containsKey(taOrder.OrderId) ) {
                    orderBYOItem.get(taOrder.OrderId).add(taOrder.id);
                } else {
                    orderBYOItem.put( taOrder.OrderId, new Set<Id>{ taOrder.Id } );
                }
            }
            
            //fetch all the Product Records for override SKUs
            Map<Id, Product2> allProds = new Map<Id, Product2>( [ SELECT Id, SAP_Ext_Id__c
                                                                 FROM Product2
                                                                 WHERE SAP_Ext_Id__c in :overridedSKus ] );
            for(Id p: allProds.keyset()){
                skuByProduct.put( allProds.get(p).SAP_Ext_Id__c, allProds.get(p) );
            }
            
            /* fetch all related PricebookEntry records */
            /* -- map Pricebook2 IDs to Order IDs to get Order-specific Pricebook2 */
            Map<Id, Id> pbIdToOrdId = new Map<Id, Id>();
            for ( Order ord : orderMap.values() ) {
                pbIdToOrdId.put( ord.Pricebook2Id, ord.Id );
            }
            /* -- query for PricebookEntries in Order Pricebook2 with desired Product2 */
            Map<Id, PricebookEntry> relatedPbes = new Map<Id, PricebookEntry>( [ SELECT Id, Pricebook2Id, Product2Id, UnitPrice
                                                                                FROM PricebookEntry
                                                                                WHERE Pricebook2Id in :pbIdToOrdId.keySet()
                                                                                and Product2Id in :allProds.keySet() ] );
            /* -- map Order IDs to Pricebook2 IDs to PricebookEntry IDs */
            Map<Id, Map<Id, Id>> ordIdToProdIdToPbeId = new Map<Id, Map<Id, Id>>();
            for ( Id pbeId : relatedPbes.keySet() ) {
                Id ordId = pbIdToOrdId.get( relatedPbes.get(pbeId).Pricebook2Id );
                Id prodId = relatedPbes.get(pbeId).Product2Id;
                if ( ordIdToProdIdToPbeId.keySet().contains(ordId) ) {
                    ordIdToProdIdToPbeId.get(ordId).put( prodId, pbeId );
                } else {
                    ordIdToProdIdToPbeId.put( ordId, new Map<Id, Id>{ prodId => pbeId } );
                }
            }
            
            /* flag overridden OrderItems for delete, and create new records */
            for(Id taOrdId : orderBYOItem.keyset()){
                String errorMessage = '';
                try{
                    for(Id i: orderBYOItem.get(taOrdId) ){
                        OrderItem daItem=oldInstances.get(i);
                        if(skuByProduct.get(daItem.Override__c) <> null){
                            /* -- add overridden OrderItem to delete list */
                            deleteItems.add(daItem);
                            validKeys.add(skuByProduct.get(daItem.Override__c).SAP_Ext_Id__c);
                            /* -- clone overridden OrderItem and replace PricebookEntry ID and Product2 Id for new item */
                            OrderItem newItem = daItem.clone(false, true, false, false);
                            newItem.Override__c = null;
                            newItem.PricebookEntryId = ordIdToProdIdToPbeId.get(daItem.OrderId).get( skuByProduct.get(daItem.Override__c).Id );
                            newItem.Product2Id = skuByProduct.get(daItem.Override__c).Id;
                            itemBySFExtId.put( daItem.SF_Ext_Id__c, newItem );
                        } else {
                            errorMessage += '<b>' + daItem.Override__c + ', </b>';
                        }
                    }
                    if(errorMessage.containsIgnoreCase(',')) {
                        errorMessage = errorMessage.mid(0, errorMessage.length() -6) +'</p>';
                    }
                    
                    /* delete and create as necessary */
                    if( !itemBySFExtId.isEmpty() ) {
                        Database.delete(deleteItems);
                        Database.insert( itemBySFExtId.values() );
                    }
                } catch(Exception e) {
                    errorMessage += '<p>'+System.Label.Error_in_Method + e.getMessage() + '</p>';//added custom label as a part of NCPSL-24844
                }
                
                /* log to the Order error log if errors encountered */
                if(!String.isBlank(errorMessage)) {
                    String oldLog;
                    if(orderMap.get(taOrdId).Order_Error_Log__c == null){
                        oldLog='';
                    } else {
                        oldLog=orderMap.get(taOrdId).Order_Error_Log__c;
                    }
                    //added constants as a part of NCPSL-24844
                    if(oldLog.containsIgnoreCase('Failed to add the following Products') && !oldLog.containsIgnoreCase(NCPConstants.check_Exception) && !oldLog.containsIgnoreCase(NCPConstants.check_Error)){
                        errorMessage = '<p>'+oldLog+', '+ errorMessage;
                    } else if (errorMessage.containsIgnoreCase(System.Label.Error_in_Method)) { //added custom label as a part of NCPSL-24844
                        errorMessage =oldLog+errorMessage;
                    } else {
                        errorMessage=oldLog+'<p>'+ System.Label.Error_Log_for_PB+'</p> <p>' + errorMessage + '</p>'; //added custom label as a part of NCPSL-24844
                    }
                }
                
                if(!String.isBlank(errorMessage)){
                    updateOrderMap.put(taOrdId,new Order( Id =taOrdId ,Order_Error_Log__c=errorMessage));
                }
            } 
            Database.update( updateOrderMap.values(), false );
        } catch(Exception e) {
        }   
    }

    //  Commented for NCPSL-15837
    public void checkEquipmentType(List<OrderItem> newOrderItems , String triggerContext){
        
        try{
            Set<Id> OrderIdSet = new Set<Id>();
            for(OrderItem orderIdList: newOrderItems){
                if(!OrderIdSet.contains(orderIdList.OrderId)){
                    OrderIdSet.add(orderIdList.OrderId);
                }
            }
            if(OrderIdSet.size()<2){
                
            Id orderId = newOrderItems[0].OrderId;
            Order orderList = [Select Type,Equipment_Type__c from Order where Id=:orderId];
            String ordType = orderList.Type;
            String ordEquipType = orderList.Equipment_Type__c;
            List<Id> prodIds = new List<Id>();
            List<Product2> errorOrderItemIds = new List<Product2>();
            for(OrderItem orderItems: newOrderItems){
                prodIds.add(orderItems.Product2Id);
            }
            List<Product2> oliET = [Select Equipment_Type__c from Product2 where Id=:prodIds];
            
            Map<Id,String> prodMapList = new Map<Id,String>();
            
            if(ordType == NCPConstants.TA_Placement_Event){  //Updated to constant as a part of NCPSL-24844
                
                for(Product2 olitem : oliET){
                    if(!prodMapList.containsKey(olitem.Id)){
                        prodMapList.put(olitem.Id, olitem.Equipment_Type__c);
                    }
                    
                }
                
                for(OrderItem ordList : newOrderItems){
                    if(prodMapList.get(ordList.product2Id)!=null){
                        if(!prodMapList.get(ordList.product2Id).contains(ordEquipType)){
                            //Updated the error messages to Custom label as a part of NCPSL-24844
                            ordList.addError(System.Label.Failed_To_Add_Products_Message +ordEquipType+System.Label.Products_Equipment_Type_Validation_Message);
                        }
                    }
                }
            }
        }
            
        }
        
        catch(Exception e){
        }
    }
    
}