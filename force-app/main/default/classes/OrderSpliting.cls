/**
* Class Name: OrderSpliting
* Created By:Tirthankar Dutta
* Created On: 1st-March-2022
* Requirement/Project Name:Release 4.3 Sprint 2: NCPSL-16942,NCPSL-16943
* Description:This class Splits single Order into multiple Order based on OrderItems Equipment type
*/


public class OrderSpliting {
    
    /***Declare variables ***/
    static List<Id> lstBlankEqipment=new List<Id>();
    static List<Id> lstNAEqipment=new List<Id>();
    static Map<string,List<Id>> uniqueEquipmentType=new  Map<string,List<Id>>();
    static Map<string,List<Id>> mapEquipmentFinal=new Map<string,List<Id>>();
    static Map<string,List<Id>> prepareProcessedInputMap;
    public static List<string> sucessFailuremsgLst;
    public static Id orderId; //Added as part of NCPSL-20078
    /****Declare Constant strings ***/
    public static final string BLANK='BLANK';
    public static final string NA='NA';
    public static final string SPECIALTY='Specialty';
    public static final string ORDER='Order';
    public static final string ORDERITEM='OrderItem';
    public static final string  READYTOSUBMIT='Ready to Submit';
    public static final string  SUBMITORDER='Submit_Order';
    public static final string  DRAFT='DRAFT';
    public static final string  INSERTREC='Insert';
    public static final string  UPDATEREC='Update';
    
    
    //First entry point from Flow and used to create a Map to hold EquipmentType vs OrderProductsId
    /****Method Name=getOrderProductFromOrderId
*****Input Param=OrderId List
*****Output Param=String
*/
    @InvocableMethod(label='SplitOrder')
    public static List<string> getOrderProductFromOrderId(List<Id> orderIds)
    {
        //https://nestlesl--shreya.lightning.force.com/lightning/r/Order/80156000001i1PoAAI/view
        //Declare Map to hold EquipmentType vs OrderProductsId 
        string sucessFailureMsg;
        sucessFailuremsgLst=new List<string>();
        Map<string,List<Id>> mapEquipmentVsProdIds;
        if(!orderIds.isEmpty())            
        {
            orderId = orderIds[0];//Added as part of NCPSL-20078
            List<OrderItem> lstOrderProducts=[SELECT Equipment_Type__c,Id FROM OrderItem WHERE OrderId = :orderIds[0]];
            if(!lstOrderProducts.isEmpty())
            {
                mapEquipmentVsProdIds=new Map<string,List<Id>>();
                for(OrderItem ordrItr: lstOrderProducts)
                {                    
                    if(string.isBlank(ordrItr.Equipment_Type__c))
                    {
                        if(!mapEquipmentVsProdIds.containsKey(BLANK))
                            mapEquipmentVsProdIds.put(BLANK,new List<Id>{ordrItr.Id});
                        else
                            mapEquipmentVsProdIds.get(BLANK).add(ordrItr.Id); 
                    }
                    else
                    {
                        string seperatedEquipment=ordrItr.Equipment_Type__c.replace(' ', '#');
                        if(!mapEquipmentVsProdIds.containsKey(seperatedEquipment))
                        {
                            mapEquipmentVsProdIds.put(seperatedEquipment,new List<Id>{ordrItr.Id});
                        }
                        else
                        {
                            mapEquipmentVsProdIds.get(seperatedEquipment).add(ordrItr.Id);
                        }
                    }
                }
            }
            // System.debug('mapEquipmentVsProdIds :'+mapEquipmentVsProdIds);
            formatOrderProductItems(mapEquipmentVsProdIds);
            if(prepareProcessedInputMap!=null && prepareProcessedInputMap.size()==0)
                prepareFinalMapForInsert(prepareProcessedInputMap);
            // System.debug('prepareProcessedInputMap from getOrderProductFromOrderId:'+prepareProcessedInputMap);
            sucessFailureMsg= prepareCloneOrderAndOrderItem(orderIds,prepareProcessedInputMap);
            sucessFailuremsgLst.add(sucessFailureMsg);
            
        }
        return sucessFailuremsgLst;
    }
    
    //***********This method create a flat-key formated map
    /****Method Name=formatOrderProductItems
*****Input Param=A map containing EquipmentType as Key and List of Ids as values
*****Output Param=void
*****Purpose=This method creates a map with Indivitual Category as key and associate product ids with them
***** eliminates NA equipment type and create a list with BLANK equipment type
*/
    private static void formatOrderProductItems(Map<string,List<Id>> mapEquipmentVsProdIds)
    {
        if(mapEquipmentVsProdIds!=null && !mapEquipmentVsProdIds.isEmpty())
        {
            for(string equipmentTypeItr:mapEquipmentVsProdIds.KeySet())
            {   
                if(equipmentTypeItr==BLANK||equipmentTypeItr==NA)
                {
                    if (equipmentTypeItr==BLANK)
                        lstBlankEqipment.addAll(mapEquipmentVsProdIds.get(BLANK));
                    else
                        lstNAEqipment.addAll(mapEquipmentVsProdIds.get(NA));
                }
                else
                {   
                    for(string indivitualCategory :equipmentTypeItr.split('#')) 
                    {
                        if(!uniqueEquipmentType.containsKey(indivitualCategory))
                        {
                            uniqueEquipmentType.put(indivitualCategory, new List<String>());
                        }
                        uniqueEquipmentType.get(indivitualCategory).addAll(mapEquipmentVsProdIds.get(equipmentTypeItr));
                    }
                }
            }
        }
        string largestElementKey=getMaxandMinElementLength(uniqueEquipmentType,'max');
        deDuplicateMapValues(uniqueEquipmentType,largestElementKey,0);
    }
    
    /******Method to find which Key in formatted map has highest number of element***/
    /****Method Name=getMaxandMinElementLength
*****Input Param=A map containing EquipmentType as Key and List of Ids as values, string to minimum and maximum elemnt
*****Output Param=string
*****Purpose=This method returns the Key which has the maximum or minimum elements as value based on the 
type parameter*/
    private static string getMaxandMinElementLength(Map<string ,List<Id>> paramMap ,String type){
        String returnValue ;
        Integer lastSize = 0 ; // setting min number
        if(type == 'min'){
            lastSize = 99999 ; //setting max number
        }
        for(String key : paramMap.keySet()){
            Integer size = 0 ;
            List<Id> values = paramMap.get(key) ;
            if(values != null && !values.isEmpty()){
                size = values.size();
            }
            if(type == 'min'){
                if(size <= lastSize ){
                    lastSize = size ;
                    returnValue = key ;
                }
            }else{
                // if(type == 'max')
                if(size >= lastSize){
                    lastSize = size ;
                    returnValue = key ;
                }
            }
        }
        system.debug('returnValue >> '+returnValue);
        return returnValue ;
    }
    
    
    /****Method to create unique value set for each key in Map ******/
    /****Method Name=deDuplicateMapValues
*****Input Param=A map containing EquipmentType as Key and List of Ids as values, 
*****string containg the key which has largest set of value,
*****integer to determine how many times the recustion will happen
*****Output Param=void
*****Purpose=This method finds out if there is any duplicate value accross the value set 
******and if found eliminate the duplicate value ****/
    private static void deDuplicateMapValues(Map<string,List<Id>> uniqueEquipmentparam,string largestKey,integer itr)
    {
        integer count=itr;
        Map<string,List<Id>> mapEquipmentIterate=new Map<string,List<Id>>();
        mapEquipmentFinal.put(largestKey,uniqueEquipmentparam.get(largestKey));
        mapEquipmentIterate.putAll(uniqueEquipmentparam);//intermediate map for looping
        mapEquipmentIterate.remove(largestKey);
        // system.debug('mapEquipmentIterate :'+mapEquipmentIterate);
        // system.debug('uniqueEquipmentparam :'+uniqueEquipmentparam);
        
        for(string itrKey:mapEquipmentIterate.keySet())
        {
            List<Id> lstIdItr=new List<Id>();
            lstIdItr.addAll(mapEquipmentIterate.get(itrKey));
            for(Id itrIds :uniqueEquipmentparam.get(largestKey))
            {   if(lstIdItr.contains(itrIds))
            {
                lstIdItr.remove(lstIdItr.indexOf(itrIds));
            }
            }
            mapEquipmentIterate.put(itrKey,new List<Id>());
            mapEquipmentIterate.get(itrKey).addAll(lstIdItr);
        }       
        string largestKeyEle=getMaxandMinElementLength(mapEquipmentIterate,'max');        
        if(count<2){           
            count++;
            deDuplicateMapValues(mapEquipmentIterate,largestKeyEle,count);
        }
        else if(count>=2){
            prepareFinalMapForInsert(mapEquipmentFinal);
        }
    }
    
    //Preparing the map which will be used to insert in database
    /****Method Name=prepareFinalMapForInsert
*****Input Param=A map containing EquipmentType as Key and List of Ids as values   
*****Output Param=void
*****Purpose=This method ccreates the map which will be used to insert OrderItem in database.It also
*****checks if the list which contails BLANK equipment type exists or not.****/
    private static void prepareFinalMapForInsert(Map<string,List<Id>> mapParamInput)
    {
        prepareProcessedInputMap=new  Map<string,List<Id>>();
        if(mapParamInput!=null && !mapParamInput.isEmpty())
        {
            for(string itrKey:mapParamInput.keySet())
            {
                if(string.isNotBlank(itrKey) && !mapParamInput.get(itrKey).isEmpty())
                {
                    prepareProcessedInputMap.put(itrKey,mapParamInput.get(itrKey));
                    
                }
            }
            if(!prepareProcessedInputMap.isEmpty() && !lstBlankEqipment.isEmpty())
            {
                for(string strKeyItr:prepareProcessedInputMap.keySet())
                {
                    prepareProcessedInputMap.get(strKeyItr).addAll(lstBlankEqipment);
                    break;
                }
            }
        }
        else{
            prepareProcessedInputMap.put(SPECIALTY,lstBlankEqipment);
        }
        System.debug('prepareProcessedInputMap :'+ prepareProcessedInputMap);
    }
    
    /****Method Name=prepareCloneOrderAndOrderItem
*****Input Param=List of OrderID which is to be cloned,A map containing EquipmentType as Key and List of Ids as values 
*****Output Param=string
*****Purpose=This method clones the parent Order and all the products added to the that parent Order****/
    private static string prepareCloneOrderAndOrderItem(List<Id> orderIdParent,Map<string,List<Id>> processedInputMapParam)
    {
        List<Id> orderItemIdLst;
        List<Order> clonedOrderList;
        Map<string,List<OrderItem>> afterClonedOrderItemMap;
        boolean isInsertOrderSucess=false;
        boolean isInsertOrderitemSucess=false;
        boolean isUpdateOrderSucess=false;
        string msgInfo='';
        Map<ID,OrderItem> mapOrderItemToClone;
        
        if(processedInputMapParam!=null && !processedInputMapParam.isEmpty())
        {
            orderItemIdLst=new List<Id>();
            for(List<Id> idsOrderItemItr:processedInputMapParam.values()){
                for(Id innerListOrderItem:idsOrderItemItr)
                {
                    orderItemIdLst.add(innerListOrderItem);
                }
            }
        }
        
        List<Order> objOrdeParent=ObjectSchemaUtil.getCreatableFieldsSOQL(ORDER, orderIdParent);
        List<OrderItem> objOrdeItemParent=ObjectSchemaUtil.getCreatableFieldsSOQL(ORDERITEM, orderItemIdLst);
        if(!objOrdeItemParent.isEmpty())
        {
            mapOrderItemToClone=new Map<ID,OrderItem>();
            for(OrderItem itrOrderItem:objOrdeItemParent)
            {
                mapOrderItemToClone.put(itrOrderItem.Id,itrOrderItem);
            }
        }
        clonedOrderList=cloneOrder(objOrdeParent,processedInputMapParam,DRAFT); 
        if(clonedOrderList!=null && clonedOrderList.size() ==1)
        {
            if(!objOrdeItemParent.isEmpty())
                objOrdeParent[0].Equipment_Type__c=clonedOrderList[0].Equipment_Type__c;
            objOrdeParent[0].status=SUBMITORDER;
            objOrdeParent[0].Bypass_Submit_Order_Date_Time__c = System.now();
            UPDATE objOrdeParent;
            msgInfo=Label.SingleOrderSucess;//'Order has been submitted to SAP';
            return msgInfo;
        }
        else{ 
            afterClonedOrderItemMap=cloneOrderItem(mapOrderItemToClone,processedInputMapParam);
            //Call to database to Insert Orders
            isInsertOrderSucess=insertUpdateOrder(clonedOrderList,INSERTREC);       
            if(isInsertOrderSucess)
            {
                isInsertOrderitemSucess=insertOrderItem(clonedOrderList,afterClonedOrderItemMap);
            }
            if(isInsertOrderSucess && isInsertOrderitemSucess)
            {
                isUpdateOrderSucess=insertUpdateOrder(clonedOrderList,UPDATEREC);
                msgInfo=Label.OrderSplitingSucess;
                return msgInfo;
            }
            if(isInsertOrderSucess==false || isInsertOrderitemSucess==false || isUpdateOrderSucess)
            {
                msgInfo=Label.OrderSplitingError ;
                return msgInfo;
            }
        }
        
        return null;
    }
    
    //Method to exact Clone an Order
    /****Method Name=cloneOrder
*****Input Param=List of OrderID which is to be cloned,A map containing EquipmentType 
******as Key and List of Ids as values,Order status as string 
*****Output Param=Cloned Order List
*****Purpose=This method determines how many Order to be cloned and created from the parent
Order with Equipment Type and set the Status of the Order****/
    private static List<Order> cloneOrder(List<Order> parentOrderParam,Map<string,List<Id>> processedInputMapParam,string statusStr)
    {
        List<Order> cloneOrder=new List<Order>();
        if(processedInputMapParam!=null && !processedInputMapParam.isEmpty()){
            Order orderToBeClone=parentOrderParam[0];
            for(string strKeyItr:processedInputMapParam.keySet())
            {
                Order cloneOrderObj=new Order();
                cloneOrderObj=orderToBeClone.Clone(false, true, false, false);
                cloneOrderObj.Equipment_Type__c=strKeyItr;
                cloneOrderObj.Status=statusStr;
                cloneOrder.add(cloneOrderObj);
            }
            
        }
        return cloneOrder;
    }
    
    //Method to exact Clone each OrderItem for the Order and preapare a map with Equipment Type 
    /****Method Name=cloneOrderItem
*****Input Param=A map containing OrderItem Id as key and Order Item as value,A map containing EquipmentType 
******as Key and List of Ids as values
*****Output Param=A map containing Equipment Type as Keyy and List of OrderItem as value
*****Purpose=This method determines how many OrderItem to be cloned and created from the parent
OrderItem with Equipment Type ****/
    private static Map<string,List<OrderItem>> cloneOrderItem( Map<ID,OrderItem> mapOrderItemToCloneParent,Map<string,List<Id>> processedInputMapParam)
    {
        Map<string,List<OrderItem>> mapOrderItemByEquipment=new Map<string,List<OrderItem>>();
        List<OrderItem> tmpOrderitemList;
        if(mapOrderItemToCloneParent!=null && !mapOrderItemToCloneParent.isEmpty()){
            for(string strKeyItr:processedInputMapParam.keySet())
            {
                List<Id> lstItempId=processedInputMapParam.get(strKeyItr);
                tmpOrderitemList=new List<OrderItem>();
                if(!lstItempId.isEmpty())
                {
                    for(Id itrId:lstItempId)
                    {
                        OrderItem tmpOrderItem=new OrderItem();
                        tmpOrderItem=mapOrderItemToCloneParent.get(itrId).Clone(false, true, false, false);
                        tmpOrderitemList.add(tmpOrderItem);
                    }
                }
                mapOrderItemByEquipment.put(strKeyItr,tmpOrderitemList);
            }
            // system.debug('mapOrderItemByEquipment clone OrderItem :'+mapOrderItemByEquipment);
        }
        return mapOrderItemByEquipment;
    }
    
    //Method to Insert and Update Order
    /****Method Name=insertUpdateOrder
*****Input Param=List of Orders, string to determine Insert or update
*****Output Param=Boolean (Sucess/Failure)
*****Purpose=This method Inserts the Order list into the database ***/
    private static boolean insertUpdateOrder(List<Order> orderLst,string operationType)
    {
        
        try{
            if(orderLst!=null && !orderLst.isEmpty() && operationType==INSERTREC){
                INSERT orderLst;
                //Added as Part of the NCPSL-20078
                if(orderId != null){
                    List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
                    ContentdocumentLink cdlInstance;
                    for(Order ord : orderLst){
                        for(ContentDocumentLink cdl : [SELECT Id,contentdocumentId
                                                       FROM ContentDocumentLink 
                                                       WHERE LinkedEntityId = :orderId]){
                                                           cdlInstance = new ContentdocumentLink();
                                                           cdlInstance.LinkedEntityId = ord.Id;
                                                           cdlInstance.contentdocumentId = cdl.contentdocumentId;
                                                           cdlInstance.ShareType = 'V';
                                                           cdlInstance.Visibility = 'AllUsers';
                                                           cdlList.add(cdlInstance);
                                                       }
                        
                    }
                    if(!cdlList.isEmpty() && cdlList.size()> 0){
                       INSERT cdlList; 
                    }
                }
            }
            if(orderLst!=null && !orderLst.isEmpty() && operationType==UPDATEREC)
            {
                for(Order ordItr:orderLst)
                {
                    ordItr.Status=READYTOSUBMIT;
                    // ordItr.Status='Submit_Order';
                }
                UPDATE orderLst; 
                if(!Test.isRunningTest()){
                    BatchClassForOrderSplitting batchObj= new  BatchClassForOrderSplitting(orderLst);
       			Database.executeBatch(batchObj, 1);
                }
                else{
                    BatchClassForOrderSplitting batchObj= new  BatchClassForOrderSplitting(orderLst);
       			Database.executeBatch(batchObj, 200); 
                }
                
                /*for(Order ordItr:orderLst)
                {
                    ordItr.Status=SUBMITORDER;
                    // ordItr.Status='Submit_Order';
                }
                UPDATE orderLst; */
            }
            return true;
        }
        catch(exception ex)
        {
            system.debug('Exception in Order :'+ex);
            return false;
        }
        
    }
    
    //Method to Insert OrderItem
    /****Method Name=insertOrderItem
*****Input Param=List of Orders,A map containing EquipmentType 
******as Key and List of OrderItem as values 
*****Output Param=Boolean (Sucess/Failure)
*****Purpose=This method Inserts OrderItem and associates them with correct Order ***/
    private static boolean insertOrderItem(List<Order> orderLst,Map<string,List<OrderItem>> afterClonedOrderItemMapParam)
    {
        Map<String,Id> mapEquipmentVsOrderId=new Map<String,Id>();
        List<OrderItem> orderItemListInsert=new List<Orderitem>();
        for(Order ordItr:orderLst)
        {
            mapEquipmentVsOrderId.put(ordItr.Equipment_Type__c,ordItr.Id);
        }
        for(string strKetItr:afterClonedOrderItemMapParam.KeySet())
        {
            List<OrderItem> ordrItemTmpLst=new List<OrderItem>();
            ordrItemTmpLst=afterClonedOrderItemMapParam.get(strKetItr);
            for(OrderItem orditmItr:ordrItemTmpLst)
            {
                orditmItr.OrderID=mapEquipmentVsOrderId.get(strKetItr);
             // **INC20333934:** Added logic to bypass a validation rule on OrderItem to resolve this incident.
                orditmItr.Bypass_Validation__c = true;
            }
            orderItemListInsert.addAll(ordrItemTmpLst);
        }
        try{
            INSERT orderItemListInsert;
            return true;
        }
        catch(exception ex){
            System.debug('Exception in OrderItem Insert :'+ex);
            return false;
        }
        
    }
    
}