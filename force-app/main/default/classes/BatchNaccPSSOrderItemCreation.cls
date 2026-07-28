/*
 * @Author: 		Cognizant
 * @Date Created: 	15/12/2021
 * @Description:	Created this batch class to insert the order products. This batch class is being called from ,
 * 				    finish method of "BatchNaccPSSOrderCreation" class. Under the default constructor we are 
 * 					assigning the value of the input parameter in variables. Then under the start method we 
 * 					are preparing the data for order product and in execute method we are inserting those 
 * 					data into "OrderItem" object. Calling another batch class (BatchPSSOrderStatusUpdate) 
 * 					from the finish method to update order status and send a process completion Email notification 
 * 					to the user.
 * @Jira Ticket     NCPSL-15708
 */

global class BatchNaccPSSOrderItemCreation implements Database.Batchable<sObject>,Database.stateful{
    
    public List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc> wrapperList = new List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc>(); 
    public List <Order> orderList = new List<Order>(); 
  public static final Id fbPricebookid=System.Label.FS_USD_USA_List_PriceFG;
    public Map<Id,String> ordWthProduct = new Map<Id,String>();  
    public List<String> distProd = new List<String>();
    public List<String> baskProd = new List<String>();
    public String UniquePO = '';
    public String compedField = '';
    // *********** NCPSL-18096 starts************ 
    public string ordrDesc='';
    // *********** NCPSL-18096 ends************ 
    public BatchNaccPSSOrderItemCreation(List<Order> allorderList,List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc> wrapPssList,String uniquePOIdentifier,String compedValue,List<String> distinctProd,
                                         List<String> distinctBasket,string ordrDesc){
        this.orderList = allorderList;
        this.wrapperList = wrapPssList;
        this.UniquePO = uniquePOIdentifier;
        this.compedField = compedValue;
        this.distProd = distinctProd; 
        this.baskProd = distinctBasket;
        // *********** NCPSL-18096 starts************ 
        this.ordrDesc=ordrDesc;
        // *********** NCPSL-18096 ends************ 
    }
    
    global List<OrderItem> start(Database.BatchableContext BC){
        List<OrderItem> lstOrderProduct = new List<OrderItem>();
        Map<String,List<GenerateNaccReportPSSOreder.PricebookDetails>> pbeDetails = new Map<String,List<GenerateNaccReportPSSOreder.PricebookDetails>>();
        Map<String,List<GenerateNaccReportPSSOreder.PricebookDetails>> pbeDetailsBasketProd = new Map<String,List<GenerateNaccReportPSSOreder.PricebookDetails>>();
        Map<String,String> orderAccMap = new Map<String,String>();
        Map<String,List<GenerateNaccReportPSSOreder.wrapperBasket>> productmap = new Map<String,List<GenerateNaccReportPSSOreder.wrapperBasket>>();
        Map<String,String> pbAccMap = new Map<String,String>();
        List<String> orderitemaccount = new List<String>();       
        List<Id> basketproductId = new List<Id>();   
        
        if(wrapperList!=null && wrapperList.size()> 0)
        {
            for(Order ordacc:orderList){
                if(ordacc.AccountId!= Null){
                    orderAccMap.put(ordacc.AccountId,ordacc.Id);
                    pbAccMap.put(ordacc.AccountId,ordacc.Pricebook2Id);
                }
            }
            
            /************************ For Single Product Only **************************************/
            
            //String fgPricebookName = 'FS USD USA List PriceFG';
            

            List<PricebookEntry> pbentry= [SELECT Id,Pricebook2Id,Product2Id,UnitPrice,Name 
                                           FROM PricebookEntry Where Product2Id IN :distProd And (Pricebook2Id =:fbPricebookid OR Pricebook2Id IN :pbAccMap.values())];
            
            for(PricebookEntry objPbe:pbentry){
                
                String pbeKey =objPbe.Pricebook2Id +'#'+ objPbe.Product2Id;                
                if(!pbeDetails.containsKey(pbeKey)){
                    pbeDetails.put(pbeKey,new List<GenerateNaccReportPSSOreder.PricebookDetails>{new GenerateNaccReportPSSOreder.pricebookDetails(objPbe.Id,
                                                                                                                                                  String.valueOf(objPbe.UnitPrice))}) ;
                }
                else{
                    
                    pbeDetails.get(pbeKey).add(new GenerateNaccReportPSSOreder.pricebookDetails(objPbe.Id,String.valueOf(objPbe.UnitPrice)));
                }
                
            }
            
            /******************************** End of Single Product ***********************************/
            
            /************************ For Busket Product Only **************************************/
            
            List<NCP_Basket_Product__c> lstBusketProd =[SELECT id,Product_Name__r.Name,
                                                        Product_Name__c, Quantity__c ,Basket_Name__r.name
                                                        FROM NCP_Basket_Product__c 
                                                        WHERE Basket_Name__r.name In :baskProd];
            
            for(NCP_Basket_Product__c objBasket:lstBusketProd){
                
                if(!basketproductId.contains(objBasket.Product_Name__c)){
                    basketproductId.add(objBasket.Product_Name__c);
                }
                if(!productmap.containsKey(objBasket.Basket_Name__r.name)){
                    productmap.put(objBasket.Basket_Name__r.name,new List<GenerateNaccReportPSSOreder.wrapperBasket>{new GenerateNaccReportPSSOreder.wrapperBasket(String.valueOf(objBasket.Product_Name__c),
                                                                                                                                                                   Integer.valueOf(objBasket.Quantity__c))} ) ;
                }
                else{
                    productmap.get(objBasket.Basket_Name__r.name).add(new GenerateNaccReportPSSOreder.wrapperBasket(String.valueOf(objBasket.Product_Name__c),
                                                                                                                    Integer.valueOf(objBasket.Quantity__c)));
                }
                
            }
            List<PricebookEntry> basketProdPbentry= [SELECT Id,Pricebook2Id,Product2Id,UnitPrice,Name 
                                                     FROM PricebookEntry 
                                                     WHERE Pricebook2Id IN :pbAccMap.values() 
                                                     AND Product2Id IN :basketproductId];
            
            for(PricebookEntry objPbebasket:basketProdPbentry){
                
                String pbeKeybasket =objPbebasket.Pricebook2Id +'#'+ objPbebasket.Product2Id;
                
                if(!pbeDetailsBasketProd.containsKey(pbeKeybasket)){
                    pbeDetailsBasketProd.put(pbeKeybasket,new List<GenerateNaccReportPSSOreder.PricebookDetails>{new GenerateNaccReportPSSOreder.pricebookDetails(objPbebasket.Id,
                                                                                                                                                                  String.valueOf(objPbebasket.UnitPrice))}) ;
                }
                else{
                    
                    pbeDetailsBasketProd.get(pbeKeybasket).add(new GenerateNaccReportPSSOreder.pricebookDetails(objPbebasket.Id,String.valueOf(objPbebasket.UnitPrice)));
                }
                
            }
            
            /************************* End of Busket Product *************************/ 
            
            for(GenerateNaccReportPSSOreder.wrapperPssNationalAcc wrapObj : wrapperList){
                Id OrderId = orderAccMap.get(wrapObj.accId);
                for(GenerateNaccReportPSSOreder.wrapperProduct lstqty:wrapObj.Product){
                    String fetchPbeKey = wrapObj.fgPricebookId+'#'+lstqty.Id;
                    String pbeId ='';
                    String prodUnitAmt ='';
                    String withProduct='Present';                    
                    
                    if(lstqty.Basket==true){
                        
                        List<GenerateNaccReportPSSOreder.wrapperBasket> prodQtydetail = productmap.get(lstqty.Name);
                        
                        if(prodQtydetail!=null && !prodQtydetail.isEmpty()){
                            for(GenerateNaccReportPSSOreder.wrapperBasket objqty:prodQtydetail){
                                String fetchBasketPbeKey = wrapObj.fgPricebookId+'#'+objqty.ProdName;
                                if(pbeDetailsBasketProd.containsKey(fetchBasketPbeKey)){
                                    Integer qty=objqty.ProdQuantity;
                                    Integer basketprodqty = Integer.valueOf(lstqty.Quantity);
                                    List<GenerateNaccReportPSSOreder.PricebookDetails> basketpbDetails=pbeDetailsBasketProd.get(fetchBasketPbeKey);
                                    for(GenerateNaccReportPSSOreder.PricebookDetails objPbeOrdItem:basketpbDetails){
                                        pbeId = objPbeOrdItem.peicebookEntryId;
                                        prodUnitAmt = objPbeOrdItem.amount;
                                        
                                    } 
                                    if(!ordWthProduct.containsKey(OrderId)){
                                        ordWthProduct.put(OrderId,withProduct);
                                    }
                                    OrderItem ordItemobj = new OrderItem();
                                    ordItemobj.Quantity = basketprodqty * qty;
                                    ordItemobj.OrderId= OrderId;
                                    ordItemobj.Product2Id=objqty.ProdName;
                                    ordItemobj.PricebookEntryId=pbeId;
                                    ordItemobj.UnitPrice=Decimal.valueOf(prodUnitAmt);
                                    ordItemobj.Comped__c=Boolean.valueOf(compedField);
                                    
                                    lstOrderProduct.add(ordItemobj);
                                }
                            }
                        }
                    }
                    else{
                        List<GenerateNaccReportPSSOreder.PricebookDetails> pbDetails=pbeDetails.get(fetchPbeKey);
                        if(pbeDetails.containsKey(fetchPbeKey) && Integer.valueOf(lstqty.Quantity)>0){
                            for(GenerateNaccReportPSSOreder.PricebookDetails objPbeOrdItem:pbDetails){
                                pbeId = objPbeOrdItem.peicebookEntryId;
                                prodUnitAmt = objPbeOrdItem.amount;
                            }
                            
                            if(!ordWthProduct.containsKey(OrderId)){
                                ordWthProduct.put(OrderId,withProduct);
                            }
                            
                            OrderItem ordrItemobj = new OrderItem();
                            ordrItemobj.Quantity = Integer.valueOf(lstqty.Quantity);
                            ordrItemobj.OrderId= OrderId;
                            ordrItemobj.Product2Id=lstqty.Id;
                            ordrItemobj.PricebookEntryId=pbeId;
                            ordrItemobj.UnitPrice=Decimal.valueOf(prodUnitAmt);
                            ordrItemobj.Comped__c=Boolean.valueOf(compedField);
                            
                            lstOrderProduct.add(ordrItemobj);
                        }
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
        BatchPSSOrderStatusUpdate updatebatchObj= new BatchPSSOrderStatusUpdate(this.orderList,this.ordWthProduct,UniquePO,ordrDesc);
        if(!Test.isRunningTest())
            Database.executeBatch(updatebatchObj, 1);
        else
            Database.executeBatch(updatebatchObj, 100);
    }
    
    
}