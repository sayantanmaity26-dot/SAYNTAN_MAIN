/*
 * @Author: 		Cognizant
 * @Date Created: 	03/12/2021
 * @Description:	This Apex class is introduced inorder to create OrderItems in an Asynchronous method/way. 
 * 					This batch class is being called from "BatchNaccPSSOrderCreation" method of "finish method"
 * 					Under the default constructor we are assigning the value of the input parameter in a 
 * 					variable. Then under the start method we are preparing the data for order item creation and in 
 * 					execute method we are inserting those data into Order item. Calling another batch 
 * 					(BatchPSSOrderStatusUpdate) class from the finish method to create order product.
 * @Last Modified   08/12/2021 NCPSL-15708 
 */

global class BatchPSSOrderItemCreation implements Database.Batchable<sObject>,database.stateful{
    
    public List <Order> orderList = new List<Order>();
    public static final Id fbPricebookid=System.Label.FS_USD_USA_List_PriceFG;
    public List <GenerateReportPSSOrder.wrapperPss> wrapperPssList = new List<GenerateReportPSSOrder.wrapperPss>();
    public Map<String,String> orderAccMap = new Map<String,String>();
    public Map<String,List<GenerateReportPSSOrder.wrapperVenue>> productmap = new Map<String,List<GenerateReportPSSOrder.wrapperVenue>>();
    public Map<String,List<GenerateReportPSSOrder.PricebookDetails>> pbeDetails = new Map<String,List<GenerateReportPSSOrder.PricebookDetails>>();
    public Map<String,String> pbAccMap = new Map<String,String>();
    public Map<Id,String> ordWthProduct = new Map<Id,String>();    
    public List<String> orderitemaccount = new List<String>();
    public List<String> distKitName = new List<String>();
    public String UniquePO = '';
    /* ***NCPSL-18553	starts **************** */
    public string orderDesc='';    
     /* ***NCPSL-18553	ends**************** */
        
     public BatchPSSOrderItemCreation(List<Order> allorderList,List<GenerateReportPSSOrder.wrapperPss> wrapPssList,string orderDescSeasonal){
        this.orderList = allorderList;
        this.wrapperPssList = wrapPssList;
        /* ***NCPSL-18553	starts **************** */
        this.orderDesc=orderDescSeasonal;
         /* ***NCPSL-18553	ends **************** */
    }
    
    global List<OrderItem> start(Database.BatchableContext BC){
        List<OrderItem> lstOrderProduct = new List<OrderItem>();  
        if(wrapperPssList!=null && wrapperPssList.size()> 0)
        {
           // List<Order> orderList= new List<Order>();
            for(GenerateReportPSSOrder.wrapperPss lst : wrapperPssList){
                
                this.UniquePO = lst.UniquePO;
                for (GenerateReportPSSOrder.wrapperVenue lstqty:lst.Kit){
                    orderitemaccount.add(lst.AccId+'#'+lstqty.kitName+'#'+lstqty.kitQuantity);
                }
                
                if(distKitName.isEmpty()){
                    distKitName.addall(lst.KitColumn);  
                }
            }
        }
        
        List<NCP_Basket_Product__c> lstBusketProd =[SELECT id,Product_Name__r.Name,
                                                    Product_Name__c, Quantity__c ,Basket_Name__r.name
                                                    FROM NCP_Basket_Product__c 
                                                    WHERE Basket_Name__r.name In :distKitName];
        
        List<Id> productId=new List<Id>();
        
        for(NCP_Basket_Product__c objBasket:lstBusketProd){
            
            if(!productId.contains(objBasket.Product_Name__c)){
                productId.add(objBasket.Product_Name__c);
            }
            if(!productmap.containsKey(objBasket.Basket_Name__r.name)){
                productmap.put(objBasket.Basket_Name__r.name,new List<GenerateReportPSSOrder.wrapperVenue>{new GenerateReportPSSOrder.wrapperVenue(String.valueOf(objBasket.Product_Name__c),
                                                                                                                                                   Integer.valueOf(objBasket.Quantity__c))} ) ;
            }
            else{
                productmap.get(objBasket.Basket_Name__r.name).add(new GenerateReportPSSOrder.wrapperVenue(String.valueOf(objBasket.Product_Name__c),
                                                                                                          Integer.valueOf(objBasket.Quantity__c)));
            }
        }
        
        for(Order ordacc:orderList){
            if(ordacc.AccountId!= Null){
                orderAccMap.put(ordacc.AccountId,ordacc.Id);
                pbAccMap.put(ordacc.AccountId,ordacc.Pricebook2Id);
            }
        }
        
        List<PricebookEntry> pbentry= [SELECT Id,Pricebook2Id,Product2Id,UnitPrice,Name 
                                       FROM PricebookEntry Where Product2Id IN :productId AND Pricebook2Id = :fbPricebookid];
        
        for(PricebookEntry objPbe:pbentry){
            
            String pbeKey =objPbe.Pricebook2Id +'#'+ objPbe.Product2Id;
            if(!pbeDetails.containsKey(pbeKey)){
                pbeDetails.put(pbeKey,new List<GenerateReportPSSOrder.PricebookDetails>{new GenerateReportPSSOrder.pricebookDetails(objPbe.Id,
                                                                                                                                    String.valueOf(objPbe.UnitPrice))}) ;
            }
            else{
                
                pbeDetails.get(pbeKey).add(new GenerateReportPSSOrder.pricebookDetails(objPbe.Id,String.valueOf(objPbe.UnitPrice)));
            }
            
        }
        
        for(String accKit:orderitemaccount){
            
            List<String> accWiseKit = accKit.split('#');
            Id accID = accWiseKit[0];
            String accKitName = accWiseKit[1];
            String quantityKit = accWiseKit[2];
            Id OrderId = orderAccMap.get(accID);
            List<GenerateReportPSSOrder.wrapperVenue> prodQtydetail = productmap.get(accKitName);
            if(prodQtydetail!=null && !prodQtydetail.isEmpty()){
                for(GenerateReportPSSOrder.wrapperVenue objqty:prodQtydetail){
                    
                    String uniqKey = pbAccMap.get(accID)+'#'+objqty.kitName;
                    String pbeId ='';
                    String prodUnitAmt ='';
                    String withProduct='Present';
                    
                    if(pbeDetails.containsKey(uniqKey) && Integer.valueOf(quantityKit)> 0){
                        
                        Integer qty=objqty.kitQuantity;
                        Integer kitqty = Integer.valueOf(quantityKit);
                        List<GenerateReportPSSOrder.PricebookDetails> pbDetails=pbeDetails.get(uniqKey);
                        for(GenerateReportPSSOrder.PricebookDetails objPbeOrdItem:pbDetails){
                            pbeId = objPbeOrdItem.peicebookEntryId;
                            prodUnitAmt = objPbeOrdItem.amount;
                            
                        } 
                        if(!this.ordWthProduct.containsKey(OrderId)){
                            this.ordWthProduct.put(OrderId,withProduct);
                        }
                        
                        OrderItem ordrItemobj = new OrderItem();
                        ordrItemobj.Quantity = kitqty * qty;
                        ordrItemobj.OrderId= OrderId;
                        ordrItemobj.Product2Id=objqty.kitName;
                        ordrItemobj.PricebookEntryId=pbeId;
                        ordrItemobj.UnitPrice=Decimal.valueOf(prodUnitAmt);
                        
                        lstOrderProduct.add(ordrItemobj);
                    }
                }
            }
            
        } 
        return lstOrderProduct;
        
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        insert scope;
    }
    global void finish(Database.BatchableContext BC){
         //*******NCPSL-18553 starts
         BatchPSSOrderStatusUpdate updatebatchObj= new  BatchPSSOrderStatusUpdate(this.orderList,this.ordWthProduct,this.UniquePO,orderDesc);
         //*******NCPSL-18553 ends
        if(!Test.isRunningTest())
            Database.executeBatch(updatebatchObj, 1); 
        else
            Database.executeBatch(updatebatchObj, 100);
    }
    
}