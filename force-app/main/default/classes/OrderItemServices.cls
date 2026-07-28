/*
 * @Author          Ryan Bailey
 * @Date Created    9/25/2019
 *
 * Description     1. Class will auto create the increment id, SAP_Ext_ID, and SF_Ext_ID on OrderItem Records
 *                  that are created within Salesforce.  Class Sorts OrderItems by Order in Map to ensure
 *                  increment id populated correctly.
 * 				   2.This Method will create Order Items as per Basket choosen by the end user.
 * 				   3.This method will automatically create Pricebook Entrys records for Order Products, if and only if the Product does not have any
 * 					corresponding Pricebook Entry
 *                 4.This Method will cascade ownership status from Basket Product to Order Products 
 *                   as per Basket choosen by the end user - For NCPSL-13691
 */
public without sharing class OrderItemServices { 


    //Fetching the authorized Order Types values from Custom Meta Data for FG/TA Types , where the baskets functionality should works.
    public static final NCP_Order_Quote_Type_Aggregator__mdt configuredTypes=[SELECT Id, DeveloperName, MasterLabel, FG_Type__c, TA_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Order_Item_Services_Class'];
	public static Map<Id, set<String>> orderIdBySKUS 	= new Map<Id, set<String>>();
    public static  Set<Id> protectRtIdSet 				= new Set<Id>();
    public static Map<String,Decimal> childByQuantity	= new Map<String,Decimal>();
    public static Map<String, String> childByOwnStatus   = new Map<String, String>();//NCPSL-13691
    public static Map<String, Boolean> childByComped  = new Map<String, Boolean>();//NCPSL-20155
    
     public static void CreateExtAndIncrementIDs(List<OrderItem> OrderItems, Map<Id, Order> orderExtId) {

        Map<Id, decimal> ordersMaxIncrement = new Map<Id, decimal>();
        Map<Id, List<OrderItem>> lineItemsOrderedByOrder = new Map<Id, List<OrderItem>>();
        Set<Id> orderItemIds = new Set<Id>();
        List<OrderItem> orderItemsToUpdate = new List<OrderItem>();
        Integer counter;


         // get all the related OrderIds
         for(OrderItem daItem : OrderItems)
         {
             orderItemIds.add(daItem.OrderId);
             if(lineItemsOrderedByOrder.get(daItem.OrderId) == null) {
                 List<OrderItem> daOrderItem = new List<OrderItem>();
                 daOrderItem.add(daItem);
                 lineItemsOrderedByOrder.put(daItem.OrderId, daOrderItem);
             }
             else {
                 List<OrderItem> daOrderItem = lineItemsOrderedByOrder.get(daItem.OrderId);
                 daOrderItem.add(daItem);
                 lineItemsOrderedByOrder.put(daItem.OrderId, daOrderItem);
             }
         }

        for(Id key : lineItemsOrderedByOrder.keySet())
        {
            //Intialize the counter to Zero
            counter = 0;

            List<OrderItem> daOrders = lineItemsOrderedByOrder.get(key);
            for(OrderItem daOrderItem : daOrders)
            {
                if(key != null){
                    if(orderExtId.get(key).Order_Number__c != null && orderExtId.get(key).SAP_Ext_Id__c == null ) {
                        Counter += 10;
                        daOrderItem.increment_id__c = counter ;
                        daOrderItem.SF_Ext_Id__c = orderExtId.get(key).Order_Number__c + '+' + counter;
                    }
                    
                    orderItemsToUpdate.add(daOrderItem);
                }
            }
        }

        // Update OrderLineItems
        Database.update(orderItemsToUpdate, false);
    }

 /*
 * @Author          Vinod Puvvada
 * @Date Created    24/2/2020
 * @Requirement		MVP+ Sprint 1
 * @Description     This Method will create Order Items as per Basket choosen by the end user.
 */
     public static void addChildsToBasketOrder(List<OrderItem> updateOrderItems) {
         //To Stop the Recurssive Process in trigger, changing the flag value to true
        	Boolean_Order_Item.flag=true;
 			Map<Id, set<Id>> oItemByBasket=new Map<Id, set<Id>>();
            Map<Id, set<String>> oBasketsMap=new Map<Id, set<String>>();
         	Map<Id,set<string>> oByBaskCodes = new Map<Id,set<string>>();
            Map<Id, set<Id>> oBasketIdsMap=new Map<Id, set<Id>>();
			Set<String> compositeKeys = new Set<String>();
			set<Id> orderIds = new set<Id>();
			Map<Id, Order> orderByType =new Map<Id, Order>();
        	Map<Id, Id> orderByAccount =new Map<Id, Id>();
            set<String> PrBascodes=new set<String>();
        	Map<Id,set<Id>> orderBYOItem =new Map<Id,set<Id>>();
			set<String> allChildCodes =new set<String>();
        	set<String> childSKUs = new set<String>();
         	Map<String, set<String>> childsByBasket = new Map<String, set<String>>();
       		Map<String, Decimal> baskByQuantity = new Map<String, Decimal>();
            set<Id> allProdIds = new set<Id>();
            set<Id> pricebookids =new set<Id>();
            List<String> AccSAPids= new List<String>();


        // ### Map of Order to Order Items
         for(OrderItem taOrder:updateOrderItems)
         {
             orderIds.add(taOrder.OrderId);
             allProdIds.add(taOrder.Product2Id);
             if(!orderBYOItem.containsKey(taOrder.OrderId))
             {
                 orderBYOItem.put(taOrder.OrderId, new set<Id>{ taOrder.Id });
             }
             else
             {
                 orderBYOItem.get(taOrder.OrderId).add(taOrder.id);
             }
         }


         //Alligning Product Id By Order Id in a Map From calling Helper Class
         
         oItemByBasket = OrderItemServicesHelper.mapProductByOrderItem(updateOrderItems);
         

         //fetching all the Order Ids and Account Ids in a Map
         for(Order daOrder:[SELECT Id, AccountId,Pricebook2Id,Order_Error_Log__c, Type FROM Order WHERE Id IN:orderBYOItem.keyset() ] )
         {
             orderByType.put(daOrder.Id, daOrder);
             orderByAccount.put(daOrder.Id, daOrder.AccountId);
             pricebookids.add(daOrder.Pricebook2Id);
             
         }
          Map<Id,pricebook2> pbMap=new Map<Id,pricebook2> ([select id,Account_DistributionChannel_ExtID__c from pricebook2 where Id IN:pricebookids]);
           for(pricebook2 pb :pbMap.values())
            {
                if(pb.Account_DistributionChannel_ExtID__c!=null){
                AccSAPids.add(pb.Account_DistributionChannel_ExtID__c.split('\\+')[0]);
                system.debug('accsap'+AccSAPids);
                }
            }
         //fetching all required Accounts through Soql query
        // Map<Id, Account> accounts = new Map<Id, Account>([SELECT Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c FROM Account WHERE Id IN :orderByAccount.Values()]);
         Map<Id, Account> accounts = new Map<Id, Account>([SELECT Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c FROM Account WHERE SAP_Ext_Id__c IN :AccSAPids]);

		 Map<Id, Product2> allBasketRecs =  BasketChildMapCustomMetaData.getBasketRecords( allProdIds );

         if(!allBasketRecs.isEmpty())
         {
             //Aligning all the Product Codes with OItem Id
             oBasketsMap = OrderItemServicesHelper.mapProductCodeByOItem(allBasketRecs, oItemByBasket);
             
             //Aligning  Basketskus by order Id
             if( !oBasketsMap.isEmpty())
             {
                 oByBaskCodes = OrderItemServicesHelper.mapBasketByOItem(oBasketsMap, orderIds, orderBYOItem);
             }             
             /*********Now need to fetch the Baskets child SkUs from Custom Object NCP Baskets */
             BasketChildMapCustomMetaData.BasketMapping bClassMap;
             bClassMap 		= BasketChildMapCustomMetaData.createBasketChildMap( allBasketRecs.keyset());
             childsByBasket = bClassMap.baskBySkus;
             baskByQuantity = bClassMap.baskByQuantities;             
         }
         
         /**Making the Map to order By Quantity for each Child Record **/
         OrderItemServicesHelper.mapItemByQuantity(childsByBasket, baskByQuantity, updateOrderItems); 
		 compositeKeys	 = OrderItemServicesHelper.mapItemByChildSKUS(childsByBasket, orderIds, oByBaskCodes, orderByType, accounts, orderByAccount);
         
         if(!compositeKeys.isEmpty())
         {
             Map<String, PriceBookEntry> pbes = Generic_Pricing_Helper.pbeGeneration(compositeKeys);

             // ## Insert Basket Items for each Order Record ##
             for(Id orderId : orderIds)
             {
                 try
                 {
                    
                    // createOrderLineItems(pbes, accounts.get(orderByAccount.get(orderId)), orderByType.get(orderId) , orderIdBySKUS.get(orderId),childByQuantity,childByOwnStatus,childByComped,pbMap);
                     createOrderLineItems(pbes, orderByType.get(orderId) , orderIdBySKUS.get(orderId),childByQuantity,childByOwnStatus,childByComped,pbMap);

                 }
                 catch(Exception e)
                 {
                     System.debug('*** Exception in OrderItemServices Class ' + e.getMessage());
                 }
             }
         }
         
         //Delete all the Baskets 
         OrderItemServicesHelper.deleteBaskets(oBasketsMap);

     }


    //public static void createOrderLineItems(Map<String, PriceBookEntry> pbes, Account daAccount, Order createdOrder, set<String> orderItems, Map<String, Decimal> childByQuantity, Map<String, String> childByOwnStatus, Map<String, Boolean> childByComped,Map<Id,Pricebook2> pbMap ) {
   public static void createOrderLineItems(Map<String, PriceBookEntry> pbes, Order createdOrder, set<String> orderItems, Map<String, Decimal> childByQuantity, Map<String, String> childByOwnStatus, Map<String, Boolean> childByComped,Map<Id,Pricebook2> pbMap ) {
      
        String errorMessage 			= '';
        List<OrderItem> itemsToInsert 	= new List<OrderItem>();
        String formattedOrderType 		= '';
        
        if(configuredTypes.FG_Type__c.containsIgnoreCase(createdOrder.Type)) {
            formattedOrderType = 'FG';
        }
        else if(configuredTypes.TA_Type__c.containsIgnoreCase(createdOrder.Type)){
            formattedOrderType = 'TA';
        }
        
        // this should not happen but just in case.
        if(orderItems == null || orderItems.size() < 1) {
            errorMessage += '<p>'+ System.label.Error_No_Items_in_the_Basket +'</p>'; //Added as a part of NCPSL-24844
        }
             string AccDistExtId= pbMap.get(createdOrder.pricebook2Id).Account_DistributionChannel_ExtID__c;
             string AccSapId= AccDistExtId.Split('\\+')[0];
        for(String daItem : orderItems) 
        {
            PriceBookEntry pbe = pbes.get(AccSapId + '+' + formattedOrderType + '+' + daItem);
            
            if(pbe != null) {
               
                //NCPSL-13691: Added Ownership Status to Order Products
                OrderItem newItem = new OrderItem(OrderId = createdOrder.id, PriceBookEntryId = pbe.id,UnitPrice = pbe.UnitPrice, Quantity = childByQuantity.get(daItem), Usage__c = childByOwnStatus.get(daItem), Comped__c = childByComped.get(daItem));
                itemsToInsert.add(newItem);
            }
            else {
                errorMessage += '<b>' + daItem + ', </b>';
            }
        }
        if(errorMessage.containsIgnoreCase(',')){
            errorMessage = errorMessage.mid(0, errorMessage.length() -6) +'</p>';
        }
        
        
        //handle Error Message
        OrderItemServicesHelper.handleErrorMessage(errorMessage, createdOrder, itemsToInsert); 
        
    }

    // Wrapper Class for Quantity Map and child skus Map  added as part of NCPSL-9732 by Vinod Puvvada
    public class BasketMapping
    {
        public Map<String, set<String>> baskBySkus;
        public Map<String, Decimal> baskByQuantities;
        public BasketMapping(Map<String, set<String>> baskBySkus, Map<String, Decimal> baskByQuantities)
        {
            this.baskBySkus = baskBySkus;
            this.baskByQuantities = baskByQuantities;
        }
    }

/*
 * @Author          Vinod Puvvada
 * @Date Created    17 th March , 2020
 * @Requirement		NCPSL-1912 Dynamically Create PriceBookEntry if not found in Salesforce
 * Description      This method will automatically create Pricebook Entrys records for Order Products, if and only if the Product does not have any
 * 					corresponding Pricebook Entry
 */
    public static void addOrderProductsFromSAP(List<OrderItem> newOrderItems , String triggerContext){

        ItemServices.addOrderProductsFromSAPItems(newOrderItems , triggerContext);
    }
    // Commented for NCPSL-15837
    public void checkEquipmentTypeFromOrder(List<OrderItem> newOrderItems , String triggerContext){
			
        	ItemServices itemServObj = new ItemServices();
            itemServObj.checkEquipmentType(newOrderItems , triggerContext);
    }
    

    /**
     *  Prevents deletion of OrderItems on Orders with record types named in the <code>OrderItemServices_preventDelete</code> custom metadata.
     *  @name       preventDelete
     *  @author     Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @version    2.0.02
     *  @since      2.0.02
     *  @param      oldOiMap    Map of old OrderItem IDs to records, taken via Trigger.oldMap
     */
    public static void preventDelete(Map<Id, OrderItem> oldOiMap) 
    {
        Map<Id, Profile> intProfMap = new Map<Id, Profile>( [ SELECT Id
                                                             FROM Profile
                                                             WHERE Name = :'Integration' ] );
        
        if ( (intProfMap == null) || intProfMap.isEmpty() ||
            ( (intProfMap != null) && !intProfMap.isEmpty() && !intProfMap.keySet().contains( UserInfo.getProfileId() ) ) ) 
        {
                /* get custom metadata record with developer names of record types on which to prevent delete */
                List<NCP_Order_Quote_Type_Aggregator__mdt> ordTypeAggList = [ SELECT FG_Record_Type__c, TA_Record_Type__c
                                                                             FROM NCP_Order_Quote_Type_Aggregator__mdt
                                                                             WHERE DeveloperName = :'OrderItemServices_preventDelete_Method' ];
                if ( (ordTypeAggList != null) && !ordTypeAggList.isEmpty() ) 
                {
                    /* check if the metadata record protects finished goods record types */
                    getProtectedRecordTypes(ordTypeAggList[0].FG_Record_Type__c);
                    
                    /* check if the metadata record protects trade asset record types */
                    getProtectedRecordTypes(ordTypeAggList[0].TA_Record_Type__c);
                    
                    /* check if there are actually products on which to actually prevent delete */
                    preventDeletionOnItems(oldOiMap);
                    
                } else {
                    System.debug( '--> OrderItemServices.preventDelete() .. no NCP Order Quote Type Aggregator ' +
                                 'metadata record (\'OrderItemServices_preventDelete\') to prevent product deletion' );
                    return;
                }
            } else {
                System.debug( '--> OrderItemServices.preventDelete() .. product delete ' +
                             'operations not prevented for Integration users' );
                return;
            }
    }
    
    //helper method to check if the metadata record protects finished goods record types or trade asset record types 
    public static void getProtectedRecordTypes(String ordTypeAggListFGTA) 
    {
        Id tmpId;
        if ( (ordTypeAggListFGTA != null) && String.isNotBlank(ordTypeAggListFGTA) ) 
        {
            for ( String daType : ordTypeAggListFGTA.split(',') ) {
                tmpId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(daType).getRecordTypeId();
                if ( tmpId != null ) {
                    protectRtIdSet.add( tmpId );
                }
            }
        }
    }
    
    //helper method to check if there are actually products on which to actually prevent delete */
    public static void preventDeletionOnItems(Map<Id, OrderItem> oldOiMap) 
    {
		//Error Message from Custom Label
        String errMessage = System.Label.preventDeleteForOrderItem;
        
        if ( (protectRtIdSet != null) && !protectRtIdSet.isEmpty() ) 
        {
            for ( OrderItem oi : [ SELECT Id, Order.RecordTypeId
                                  FROM OrderItem
                                  WHERE Id in :oldOiMap.keySet()
                                  and Order.RecordTypeId in :protectRtIdSet and active__c =  true ] ) 
            {
                oldOiMap.get(oi.Id).addError(errMessage);
            }
        } else {
            System.debug( '--> OrderItemServices.preventDelete() .. no Order record ' +
                         'types on which to prevent product deletion' );
            return;
        }
    }

}