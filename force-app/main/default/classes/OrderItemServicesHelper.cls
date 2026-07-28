public without sharing class OrderItemServicesHelper {
    
/*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     This Method will create Order Items as per Basket choosen by the end user.
*/
    public static Map<Id,set<Id>> mapProductByOrderItem(List<OrderItem> updateOrderItems) 
    {
        Map<Id,set<Id>> oItemByBasket =new Map<Id,set<Id>>();
        
        for(OrderItem taOrder:updateOrderItems)
        {
            if(!oItemByBasket.containsKey(taOrder.Id))
            {
                oItemByBasket.put(taOrder.Id, new set<Id>{taOrder.Product2Id});
            }
            else
            {
                oItemByBasket.get(taOrder.Id).add(taOrder.Product2Id);
            }
        }
        return oItemByBasket;
    }
    
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Aligning all the Product Codes with OItem Id
*/
    public static Map<Id, set<String>> mapProductCodeByOItem(Map<Id, Product2> allBasketRecs, Map<Id,set<Id>> oItemByBasket) 
    {
        Map<Id, set<String>> oBasketsMap=new Map<Id, set<String>>();
        
        for(Id OItemId:oItemByBasket.keySet())
        {
            for(Product2 daProduct : allBasketRecs.values())
            {
                if(oItemByBasket.get(OItemId).contains(daProduct.Id))
                {
                    if( oBasketsMap.containsKey(OItemId))
                    {
                        oBasketsMap.get(OItemId).add( daProduct.SAP_Ext_Id__c );
                    }else
                    {
                        oBasketsMap.put( OItemId, new set<String>{ daProduct.SAP_Ext_Id__c }  );
                    }
                }
            }
        }
        
        return oBasketsMap;
    }
    
    
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Aligning all the Basket Codes with OItem Id
*/
    public static Map<Id, set<String>> mapBasketByOItem(Map<Id, set<String>> oBasketsMap, set<Id> orderIds, Map<Id,set<Id>> orderBYOItem) 
    {
        Map<Id,set<string>> oByBaskCodes = new Map<Id,set<string>>();
        
        for(Id ordId :orderIds )
        {
            for(Id oitem: orderBYOItem.get(ordId))
            {
                if(oBasketsMap.containsKey(oitem))
                {
                    if(!oByBaskCodes.containsKey(ordId) )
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
        
        
        return oByBaskCodes;
    }
    
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Making the Map to order By Quantity for each Child Record
* @Modified		   Included Map to order By Ownership Status for each Child Record:NCPSL-13691
*/
    public static void mapItemByQuantity(Map<String, set<String>> childsByBasket,Map<String, Decimal> baskByQuantity, List<OrderItem> updateOrderItems) 
    {
        Map<String,Decimal> oItemByBasSku	= new Map<String,Decimal>();
        Map<String,String> oItemByBasSkuOwn	= new Map<String,String>();
        Map<String,Boolean> oItemByBasSkuComped	= new Map<String,Boolean>();
        if(!childsByBasket.isEmpty())
        {
            for(OrderItem oItem:updateOrderItems){
                oItemByBasSku.put(oItem.SKU__C,oItem.Quantity);
                //NCPSL-13691
                oItemByBasSkuOwn.put(oItem.SKU__C, oItem.Usage__c);
                //NCPSL-20155
                oItemByBasSkuComped.put(oItem.SKU__C, oItem.Comped__c);   
            }
            
            /*** Calculating the Quantity for each Order Product SKU ***/
            calculateQuantity(childsByBasket, oItemByBasSku, oItemByBasSkuOwn, baskByQuantity,oItemByBasSkuComped );
        }
        
    }
    
    /*
    * @Modified		   Included Ownership Status for each Child Record:NCPSL-13691
	*/
    public static void calculateQuantity(Map<String, set<String>> childsByBasket, Map<String,Decimal> oItemByBasSku, Map<String, String> oItemByBasSkuOwn, Map<String, Decimal> baskByQuantity,Map<String, Boolean> oItemByBasSkuComped) 
    {
        Decimal bInput;
        String compKey;
        Map<String,Decimal> childByQuantity = new  Map<String,Decimal>();
        //NCPSL-13691
        Map<String, String> childByOwnStatus = new  Map<String, String>();
        //NCPSL-20155
        Map<String, Boolean> childByComped = new Map<String, Boolean>();
        
        for(String basKey:childsByBasket.keySet())
        {
            if(childsByBasket.get(basKey).size()>0 ){
                for(String s: childsByBasket.get(basKey))
                {
                    compKey = s+'+'+basKey;
                    bInput = ((oItemByBasSku.get(basKey) ) * (baskByQuantity.get(compKey)));
                    if( childByQuantity.containsKey(s))
                    {
                        childByQuantity.put(s,childByQuantity.get(s)+bInput);
                    }else{
                        childByQuantity.put(s,bInput);
                    }
                    
                    //NCPSL-13691
                    if( childByOwnStatus.containsKey(s))
                    {
                        childByOwnStatus.put(s,childByOwnStatus.get(s));
                    }else{
                        childByOwnStatus.put(s,oItemByBasSkuOwn.get(basKey));
                    }
                    //NCPSL-20155
                    if( childByComped.containsKey(s))
                    {
                        childByComped.put(s,childByComped.get(s));
                    }else{
                        childByComped.put(s,oItemByBasSkuComped.get(basKey));
                    }
                }
            }
        }
        OrderItemServices.childByQuantity = childByQuantity;
        //NCPSL-13691
        OrderItemServices.childByOwnStatus = childByOwnStatus;
        //NCPSL-20155
        OrderItemServices.childByComped = childByComped;
    }
    
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Making the Map to order By child SKUs. 
*/
    public static Set<String> mapItemByChildSKUS(Map<String, set<String>> childsByBasket, set<Id> orderIds, Map<Id,set<string>> oByBaskCodes, Map<Id, Order> orderByType, Map<Id, Account> accounts, Map<Id, Id> orderByAccount) 
    {
        Map<Id, set<String>> orderIdBySKUS = new Map<Id, set<String>>();
        Set<String> compositeKeys 		   = new Set<String>();
        List<Account> accountsList 		   = accounts.Values();
        
        if(!childsByBasket.isEmpty())
        {
            orderIdBySKUS = getOrderIdBySKU(orderIds, oByBaskCodes, childsByBasket);
            
            //Assigning the target value to OrderIemServices Class Variable
            OrderItemServices.orderIdBySKUS = orderIdBySKUS;
            
            for(Id orderId:orderIds)
            {
                set<String> subsetKeys =new set<String>();
                //if(orderByType.get(orderId)!=null && orderIdBySKUS.get(orderId).size()>0 && accounts.get(orderByAccount.get(orderId))!=null && orderByAccount.get(orderId)!=null){
                if(orderByType.get(orderId)!=null && orderIdBySKUS.get(orderId).size()>0 && orderByAccount.get(orderId)!=null){
                    subsetKeys=Generic_Pricing_Helper.generateCompositeKey(orderByType.get(orderId).Type,orderIdBySKUS.get(orderId),accountsList,true);
                    compositeKeys.addAll(subsetKeys);
                }
            }
        }
        return compositeKeys;
    }
    
    
    public static Map<Id, set<String>> getOrderIdBySKU(set<Id> orderIds, Map<Id,set<string>> oByBaskCodes, Map<String, set<String>> childsByBasket ) 
    {
        Map<Id, set<String>> orderIdBySKUS = new Map<Id, set<String>>();
        
        for(Id orderId: orderIds)
        {
            for(String s:oByBaskCodes.get(orderId))
            {
                if(childsByBasket.containsKey(s)){
                    
                    if(!orderIdBySKUS.containsKey(orderId))
                    {
                        orderIdBySKUS.put(orderId, childsByBasket.get(s));
                    }
                    else
                    {
                        orderIdBySKUS.get(orderId).addAll(childsByBasket.get(s));
                    }
                }
            }
        }
        
        return orderIdBySKUS;
    }
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Aligning all the Basket Codes with OItem Id
*/
    public static void deleteBaskets(Map<Id, set<String>> oBasketsMap) 
    {
        try
        {
            delete [select id from OrderItem where id in:oBasketsMap.keyset()];
        }
        catch(Exception e){
            System.debug('*** Exception in OrderItemServices Class  ' + e.getMessage());
        }
    }
    
    
    /*
* @Author          Vinod Puvvada
* @Date Created    11/19/2020
* @Requirement	   MVP+ Sprint 1
* @Description     Insert all the Child Records of Added Baskets
*/
    public static void handleErrorMessage(String errorMessage, Order createdOrder, List<OrderItem> itemsToInsert) 
    {
        try 
        {
            insert itemsToInsert;
        }
        catch(Exception e) {
            system.debug('error'+e.getMessage());
            errorMessage += '<p>' + System.label.Error_Failed_to_Insert + '' + e.getMessage() + '</p>'; //Added as a part of NCPSL-24844
        }
        
        if(!String.isBlank(errorMessage)) {
            if(createdOrder.Order_Error_Log__c == null){
                createdOrder.Order_Error_Log__c='';
            }
            String oldLog=createdOrder.Order_Error_Log__c;
            //Added Error_Fail_to_add_Order_Products as a part of NCPSL-24844
            if(oldLog.containsIgnoreCase(System.label.Error_Failed_to_add_Products) && !oldLog.containsIgnoreCase('Exception') && !oldLog.containsIgnoreCase('Error')){
                createdOrder.Order_Error_Log__c = '<p>'+oldLog+', '+ errorMessage;
            }else if(errorMessage.containsIgnoreCase(System.label.Error_Failed_to_Insert)){ //Added as a part of NCPSL-24844
                createdOrder.Order_Error_Log__c =oldLog+errorMessage;
            }else{
                createdOrder.Order_Error_Log__c =oldLog+'<p>'+ System.Label.Error_Log_for_PB+'</p> <p>' + errorMessage + '</p>';  //Added as a part of NCPSL-24844
            }
            
            update createdOrder;
            
        }
    }
    
}