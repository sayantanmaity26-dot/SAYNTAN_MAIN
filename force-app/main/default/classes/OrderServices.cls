public with sharing class OrderServices {
    private OrderServices(){
        //Empty constructor
    }
    public static OrderItem oli;
    public static Id userprofileId= userinfo.getProfileId();
    public static String userProfileName=[Select Id,Name from Profile where Id=:userprofileId].Name;  
    /* Checks to make sure all Order Line Items are in "Ready to Submit" = true.  If not, throw an
* error to the end user to correct before sending Order to SAP thru CPI Interface
*/
    public static void validateOLIsReadyForSubmit(List<Order> newOrders, Map<Id, Order> oldOrdersMap) {
        boolean lineItemNotReady = false;
        boolean lineItemProductInActive = false;
        List<Id> ordersToValidate = new List<Id>();
        List<OrderItem> ordId =new List<Orderitem>();
        //List<OrderItem> lstOrderItems =new List<Orderitem>();
        if(!newOrders.isEmpty()){
            for(Order daOrder : newOrders) {    //Updated NCPConstants.Submit_Order as part of NCPSL-24844        	
                if((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && daOrder.Status != oldOrdersMap.get(daOrder.Id).Status){
                    //Start :NCPSL-4042 changes
                    daOrder.EffectiveDate=System.today();
                    //End : NCPSL-4042 changes
                    ordersToValidate.add(daOrder.Id);
                }    
            } 
            if(!ordersToValidate.isEmpty()){
                lineItemProductInActive =orderservices.checkProductIsActive(ordersToValidate);
                ordId =[select Id, Ready_To_Submit__c from OrderItem where OrderId in :ordersToValidate And Ready_to_Submit__c = false];
                
                if(!ordId.IsEmpty()){
                    lineItemNotReady = true; 
                }
            }
            if(lineItemProductInActive){
                newOrders[0].addError(System.label.Order_Product_Validation_Before_Submitting_to_SAP);
            }
            else if(lineItemNotReady) {
                newOrders[0].addError(System.label.OrderItem_Ready_For_Submit_Check);
            } 
        }
    }
    
    /*Method Name-updateRecordType
*Description- It is called by orderTriggerHandler class and it is used to update the record type of 
order based on there order type. when it is submitted from Draft to Submitted status.
*/
    public static void updateRecordType(List<Order> oldOrder,List<Order> newOrder) {
        List<Id> ordersToChangeRec = new List<Id>();
        List<Order> ordRecUpdate =new List<Order>();
        /* flag which orders meet criteria to update with submitted record type */
        for ( Order Ord : newOrder ) {
            for ( Order oldOrd : oldOrder ) {  //Updated NCPConstants.Submit_Order;NCPConstants.Ready_to_Submit as part of NCPSL-24844
                if ( (oldOrd.Id == Ord.Id) && (NCPConstants.Submit_Order).equalsIgnoreCase(Ord.Status) &&
                    (Ord.Type != '') && (NCPConstants.Ready_to_Submit).equalsIgnoreCase(oldOrd.Status) ) {
                        ordersToChangeRec.add(Ord.Id);
                    }
            }
        }
        
        /* if any orders meet the criteria, update */
        if ( !ordersToChangeRec.isEmpty() ) {
            ordRecUpdate = [ SELECT Id, RecordTypeId, Type
                            FROM Order
                            WHERE Id in :ordersToChangeRec ];
            if ( !ordRecUpdate.isEmpty() ) {
                
                prepareOrderUpdate(ordRecUpdate);
                
                Database.update(ordRecUpdate);
            }
        }
    }
    
    
    public static void prepareOrderUpdate(List<Order> ordRecUpdate) {
        /* map draft record type to submitted record type */
        Map<Id, Id> ordRecTypeMap = new Map<Id, Id>();
        for ( NCP_Order_Record_Type_Mapping__mdt ortm : [ SELECT Draft_Record_Type__c, Submitted_Record_Type__c
                                                         FROM NCP_Order_Record_Type_Mapping__mdt ] ) {
                                                             /* -- get record type IDs from API names stored in custom metadata */
                                                             Id draftRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(ortm.Draft_Record_Type__c).getRecordTypeId();
                                                             Id submittedRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(ortm.Submitted_Record_Type__c).getRecordTypeId();
                                                             if ( (draftRecTypeId != null) && (submittedRecTypeId != null) ) {
                                                                 /* -- mapping done because updating to submitted record types based on draft */
                                                                 ordRecTypeMap.put( draftRecTypeId, submittedRecTypeId );
                                                                 
                                                             }
                                                         }
        
        for ( Order ord : ordRecUpdate ) {
            /* -- update record type with value from map */
            ord.RecordTypeId = ordRecTypeMap.get(ord.RecordTypeId);
        }
    }
    
    /*Method Name-updateRecTypeIntegrationOrders
*Description- It is called by orderTriggerHandler class and it is used to update the record type of 
order based on there order type. Changing the record type when SAP sends an order directly to Salesforce.
*/
    public static void updateRecTypeIntegrationOrders(List<Order> newOrder){
        Id profileId= userinfo.getProfileId();
        Id userId=userinfo.getUserId();
        if(userProfileName == system.label.SYS_Integration){
            List<Id> ordersToChangeRec = new List<Id>();
            List<Order> ordRecUpdate =new List<Order>();
            for(Order Ord : newOrder) {
                ordersToChangeRec.add(Ord.Id);
            }
            
            ordRecUpdate =[SELECT Id, RecordTypeId,Type,CreatedById FROM Order where 
                           Id IN : ordersToChangeRec];
            if ( !ordRecUpdate.isEmpty() ) {
                
                updateOrders(ordRecUpdate,userId);
                
            } 
        }
    } 
    
    /*
* Method Name: updateOrders 
* Called in the method: updateRecTypeIntegrationOrders.  It takes 2 parameters. the record to update 
*/
    public static void updateOrders(List<Order> ordRecUpdate, Id userId){
        /* map draft record type to submitted record type */
        Map<String, Id> ordRecTypeMap = new Map<String, Id>();
        for ( NCP_Order_Record_Type_Mapping__mdt ortm : [ SELECT DeveloperName, Submitted_Record_Type__c
                                                         FROM NCP_Order_Record_Type_Mapping__mdt ] ) 
        {
            /* -- get record type IDs from API names stored in custom metadata */
            Id submittedRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(ortm.Submitted_Record_Type__c).getRecordTypeId();
            if ( submittedRecTypeId != null ) 
            {
                /* -- mapping done because updating to submitted record types based on draft */
                ordRecTypeMap.put( ortm.DeveloperName, submittedRecTypeId );
                
            }
        }
        
        for ( Order ord : ordRecUpdate ) {
            if(userProfileName == system.label.SYS_Integration && ord.CreatedById == userId){
                /* -- update record type with value from map */
                ord.RecordTypeId = ordRecTypeMap.get(ord.Type);
            }
        }
        Database.update(ordRecUpdate);
    } 
    
    public static void setPricebookId(List<Order> newOrdList){
        List<Account> acc = new List<Account>();
        List<Id> accId = new List<Id>();
        String fgPb = System.Label.FS_USD_USA_List_PriceFG_Name;
        String taPb = System.Label.FS_USD_USA_List_PriceTA_Name;
        List<String> pricebookList = new List<String>();
        pricebookList.add(fgPb);
        pricebookList.add(taPb);
        Map<String,Id> pricebookIdMap = new Map<String,Id>();
        for (Order daOrder2:newOrdList){
            accId.add(daOrder2.AccountId);
        }
        List<Pricebook2> pricebookLst =  [SELECT Id,Name From Pricebook2 where name IN :pricebookList  LIMIT 100];
        for(Pricebook2 iter : pricebookLst){
            if(iter.Name == System.Label.FS_USD_USA_List_PriceFG_Name ){
                //Updated NCPConstants as a part of NCPSL-24844
                pricebookIdMap.put(NCPConstants.Finished_Goods,iter.Id);
                pricebookIdMap.put(NCPConstants.Finished_Goods_Sample,iter.Id);
            }
            else{
                pricebookIdMap.put('TradeAsset',iter.Id);
            }
        }
        if(!accId.isEmpty())
        {acc=[select Id,Pricebook_TradeAssets__c,Pricebook_FinishedGoods__c from Account where Id=:accId Limit 1];
         }
        List<String> ordType = new List<String>();
        //Updated NCPConstants as a part of NCPSL-24844
        ordType.add(NCPConstants.TA_Retrieval);
        ordType.add(NCPConstants.TA_Placement);
        ordType.add(NCPConstants.TA_Placement_Event);
        ordType.add(NCPConstants.TA_Retrieval_Event);
        for (Order daOrder:newOrdList){
           // for(Account accRec : acc){ //Added NCPConstants as a part of NCPSL-24844
                if((NCPConstants.Finished_Goods.equalsIgnoreCase(daOrder.Type) || NCPConstants.Finished_Goods_Sample.equalsIgnoreCase(daOrder.Type))){
                    daOrder.Pricebook2Id= pricebookIdMap.get(daOrder.Type);
                }
                else if((ordType.contains(daOrder.Type))){
                    daOrder.Pricebook2Id=pricebookIdMap.get('TradeAsset');
                }
           // }
        } 
        
    }
    /* Method Name -checkProductIsActive
* Description - This method is called by validateOLIsReadyForSubmit and it is checking whether the orderitem which is
* 				submitted has product or price book entry should not be Inactive.
*/
    public static Boolean checkProductIsActive(List<Id> orderId){
        boolean lineItemNotReady = false;
        List<OrderItem> ordItemId =new List<Orderitem>();
        
        ordItemId = [select Id, Ready_To_Submit__c,Inactive_Listing__c from OrderItem where OrderId in :orderId And Inactive_Listing__c =True];
        if(!ordItemId.IsEmpty()){
            return true; 
        }
        return false;
    } 
    
    
    /* author - Vinod Puvvada    
* Method Name -checkForOrderStatusUpdate
* Description - This Method is written to check the Order status has changed to 'Sending To SAP',
* 				if it is changed, the Order's OrderLineItems SAP Ext Id should be incremented by
* 				Multiples of 10
*/
    public static void checkForOrderStatusUpdate( Map<Id, Order> oldOrdersMap, List<Order> newOrders)
    {
        
        Order oldRec 				= new Order();
        Map<Id, Order> orderMap 	= new Map<Id, Order>();
        set<Id> validOrderRecIds 	= new set<Id>();
        
        /*
* Store all Order Ids into a set 'validOrderRecIds'
*/
        for(Order daOrder : newOrders )
        {
            oldRec = oldOrdersMap.get(daOrder.Id);
                     //Updated NCPConstants as a part of NCPSL-24844
            if( ((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && (NCPConstants.Ready_to_Submit).equalsIgnoreCase(oldRec.Status))
               || ((NCPConstants.Draft).equalsIgnoreCase(oldRec.Status)
                   && (NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status)
                   && NCPConstants.Pre_Scheduled_Shipment_Order.equalsIgnoreCase(daOrder.Type))) //Added NCPConstants as a part of NCPSL-24844
            {
                orderMap.put(daOrder.Id, daOrder);
            }
        }
        
        
        if( ! orderMap.isEmpty())
        {
            //Query Order Line Items from the Valid Orders which are in the Map Name:orderMap
            List<OrderItem> oItems = [select Id, OrderId, SF_Ext_Id__c 
                                      from OrderItem where OrderId IN:orderMap.keySet()];
            
            //Call OrderItem SAP_Ext_Id Increment Function 
            OrderItemServices.CreateExtAndIncrementIDs(oItems, orderMap);
        }
    } 
    
    //Commenting Below method as functionality has been covered through a customize button.
    /* public static void tradeAssetOrders(List<Order> newOrd){
List<Asset> assetList = new List<Asset>();
List<OrderItem> daOrderItems = new List<OrderItem>();
List<Product2> daProduct = new List<Product2>();
List<PricebookEntry> pbeList = new List<PricebookEntry>();
List<Account> accountsList  = new List<Account>();
Map<Id,Account> acctToProductMap = new Map<Id,Account>(); 
Map<Id,Id> pbToProductMap = new Map<Id,Id>(); 
Map<Id,Decimal> pbToProductUnitMap = new Map<Id,Decimal>(); 
List<Id> orderAccountIdList = new List<Id>();
List<Id> priceBookIds = new List<Id>(); 
List<Id> accountProductIds = new List<Id>(); 	
List<Id> productIdsTARfamily = new List<Id>();
//NCPSL-6968:profile check is added as part of this story.
if(userProfileName!=system.label.SYS_Integration){
for(Order ord:newOrd){
if('TA_Retrieval'.equalsIgnoreCase(ord.Type)){
orderAccountIdList.add(ord.AccountId);
} 
}
accountsList =[Select Id,SAP_Ext_Id__c,Name,Pricebook_TradeAssets__c from Account where Id IN:orderAccountIdList];
for(Account acc : accountsList){
priceBookIds.add(acc.Pricebook_TradeAssets__c);
}

assetList=[select Id,AccountId,Position__c,Product2Id,Product_SKU_Formula__c,Venue__c,Nestle_Serial_Number__c,Manufacture_Serial_Number__c from Asset where AccountId IN:orderAccountIdList and Product_SKU_Formula__c!=null and Position__c = 'Loan'];

if(!assetList.isEmpty()){
for(Asset a:assetList){
accountProductIds.add(a.Product2Id);
}
daProduct=[Select Id,SAP_Ext_Id__c from Product2 where Id IN:accountProductIds and Material_Type__c='ZGNV'and IsActive=True];
for(Product2 prd:daProduct){
productIdsTARfamily.add(prd.Id);
}
if(!productIdsTARfamily.isEmpty() && !priceBookIds.isEmpty()){
pbeList = [SELECT 
Id, Pricebook2Id, 
Product2Id,UnitPrice FROM 
PricebookEntry WHERE 
Product2Id IN:productIdsTARfamily 
AND Pricebook2Id IN :priceBookIds AND IsActive = true];
for(PricebookEntry pb:pbeList){
pbToProductMap.put(pb.Product2Id,pb.Id);
pbToProductUnitMap.put(pb.Product2Id,pb.UnitPrice);
}
}
for(Order ordr:newOrd){
for(Asset ast:assetList){
if(!pbeList.isEmpty()){
if(pbToProductMap.containsKey(ast.Product2Id) && pbToProductUnitMap.containsKey(ast.Product2Id)){
oli=new OrderItem(OrderId=ordr.Id,Trade_Asset_Name__c=ast.Id,Venue__c=ast.Venue__c,Nestle_Serial_Number__c=ast.Nestle_Serial_Number__c,UnitPrice=pbToProductUnitMap.get(ast.Product2Id),PriceBookEntryId=pbToProductMap.get(ast.Product2Id),Quantity=1);
daOrderItems.add(oli);
}
}
}

system.debug('##OLI'+daOrderItems);
}
insert daOrderItems;
}      
}
}  */
    
    /* Start:NCPSL_16651 All the validations that occur on Submit Button should happen when the user changes 
* the Order Status to Sending to SAP using Salesforce Path or the Status field on the Order
*/
    public static void handleOrderStatusChange(List<Order> newOrders, Map<Id, Order> newOrdersMap, Map<Id, Order> oldOrdersMap) {
        Set<Id> ordersToValidate = new Set<Id>();
        List<OrderItem> lstOrderItems =new List<Orderitem>();
        
        if(!newOrders.isEmpty()){
            for(Order daOrder : newOrders) {
                         //Updated NCPConstants as a part of NCPSL-24844
                if(daOrder.Type !=NCPConstants.Pre_Scheduled_Shipment_Order){
                    
                    if((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && daOrder.Status != oldOrdersMap.get(daOrder.Id).Status 
                       &&  !(NCPConstants.Ready_to_Submit).equalsIgnoreCase(oldOrdersMap.get(daOrder.Id).Status)){
                           daOrder.addError(System.label.Order_Validation_Before_Submitting_To_SAP);
                           
                       } //Updated NCPConstants as a part of NCPSL-24844
                    else if((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && daOrder.Status != oldOrdersMap.get(daOrder.Id).Status 
                            && (NCPConstants.Finished_Goods_Sample).equalsIgnoreCase(daOrder.Type)  && (daOrder.Total_Items__c >= 25 || daOrder.Total__c >= 500))
                    {
                        ordersToValidate.add(daOrder.Id);
                        // if(!Test.isRunningTest())
                             //Commented For NCPSL-18319
                             //sendOrderNotification(daOrder,System.label.Order_Validation_With_Type_Finished_Goods_Sample_Total_ItemsCount);
                        
                    } //Updated NCPConstants as a part of NCPSL-24844
                    else if((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && daOrder.Status != oldOrdersMap.get(daOrder.Id).Status 
                            && (NCPConstants.TA_Placement_Event).equalsIgnoreCase(daOrder.Type) && daOrder.Total__c > 10000)
                    {        
                        ordersToValidate.add(daOrder.Id);
                        if(!Test.isRunningTest())
                        	sendOrderNotification(daOrder,System.label.Order_Validation_With_Type_TA_Placement_Event_Total_ItemsCount);
                        
                    } 
                    //Updated NCPConstants as a part of NCPSL-24844
                    if((NCPConstants.Submit_Order).equalsIgnoreCase(daOrder.Status) && daOrder.Status != oldOrdersMap.get(daOrder.Id).Status) {                    	
                        ordersToValidate.add(daOrder.Id);
                    }   
                }
            } 
			//Modified Code
			List<OrderItem> ordritemList=[Select Id,OrderId, Ready_To_Submit__c,Inactive_Listing__c from OrderItem where OrderId in:ordersToValidate];
			Map<Id,List<OrderItem>> maporderIdvsOrderItem=new Map<Id,List<OrderItem>>();
			if(!ordritemList.isEmpty())
			{
				for(OrderItem ordrItmObj:ordritemList)
				{
					if(!maporderIdvsOrderItem.ContainsKey(ordrItmObj.OrderId))
					{
						 maporderIdvsOrderItem.put(ordrItmObj.OrderId,new List<OrderItem>{ordrItmObj});
					}
					else{
						maporderIdvsOrderItem.get(ordrItmObj.OrderId).add(ordrItmObj);
					}
					
				}
			}
            //modified as a part of NCPSL-24844
              for(Order ordr : [Select id from Order where Id in :ordersToValidate] ){
                Boolean inactivelisting=false;
                Boolean readytosubmitfalse = false;
                Order actualorder = newOrdersMap.get(ordr.id);
                //added as part of NCPSL-24844
                List<OrderItem> items = maporderIdvsOrderItem.get(ordr.Id);
                  
                if(maporderIdvsOrderItem.get(ordr.Id)!=null && !maporderIdvsOrderItem.get(ordr.Id).isEmpty()){
                    for(OrderItem oli: maporderIdvsOrderItem.get(ordr.Id) ){
                        
                        if(oli.Inactive_Listing__c == true){
                            inactivelisting = true;
                        }
                        if(oli.Ready_to_Submit__c == false){
                            readytosubmitfalse = true;
                        }
                    }
                }
                if(inactivelisting){
                    // actualorder.addError(System.label.Order_Product_Validation_Before_Submitting_to_SAP);
                }
                else if(readytosubmitfalse) {
                    // actualorder.addError(System.label.OrderItem_Ready_For_Submit_Check);
                } 
                 //updated as part of NCPSL-24844
                else if(items == null || items.isEmpty()){
                    actualorder.addError(System.label.Order_Validation_With_No_Products);
                } 
                //End:NCPSL_16651   
            } 
            
        }     
    }
    
    public static void sendOrderNotification(Order objOrder, String errmsg){
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
                                                   FROM CustomNotificationType 
                                                   WHERE DeveloperName='OrderStatusNotification'];
        Set<String> addressee = new Set<String>();
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Order Notification');                   
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(objOrder.Id);
        addressee.add(objOrder.LastModifiedById);    
        notification.setBody(errmsg);
        try {
            notification.send(addressee);
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
        

        
    }
}