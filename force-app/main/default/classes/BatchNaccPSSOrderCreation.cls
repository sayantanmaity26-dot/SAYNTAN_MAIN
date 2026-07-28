/*
 * @Author: 		Cognizant
 * @Date Created: 	14/12/2021
 * @Description:	This Apex class is introduced inorder to create Orders in an Asynchronous method/way. 
 * 					This batch class is being called from "orderCreation" method of "GenerateNaccReportPSSOreder"
 * 					class. Under the default constructor we are assigning the value of the input parameter in a 
 * 					variable. Then under the start method we are preparing the data for order creation and in 
 * 					execute method we are inserting those data into Order object. Calling another batch 
 * 					(BatchNaccPSSOrderItemCreation) class from the finish method to create order product.
 * @Jira Ticket     NCPSL-15708
 * @Last Modified   15/16/2021 NCPSL-16209 
 */


global class BatchNaccPSSOrderCreation implements Database.Batchable<sObject>,database.stateful{
    public List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc> wrapperPssNationalAccList = new List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc>();
    public List<Order> objList= new List<Order>();               
    public List<String> distProd = new List<String>();
    public List<String> baskProd = new List<String>();
    public List<Order> objListFinal= new List<Order>();
    public String csaPartner = System.Label.CSA_Partner;
    public String poIdentifier='';
    //public Integer poCount=1; Remove this logic as a part of MR 4.2 release (NCPSL-15708)
    
    public List<String> orderitemaccount = new List<String>();
    public List<String> distKitName = new List<String>();
    public String compedVal = '';
    public String shipDate = '';
    public String uniquePO = '';
    public String shippingYear = '';
    // *********** NCPSL-18096 starts************ 
    public Map<string,string> mapsapIdPoNumber=new Map<string,string>();
    public string ordrDesc='';
     // *********** NCPSL-18096 ends************ 
     public BatchNaccPSSOrderCreation(List<GenerateNaccReportPSSOreder.wrapperPssNationalAcc> wrapPssList,String compedField,String shippingDate,
                                     String uniqueIdentifier,String shipYear,Map<string,string> mapsapIdVsPoNumber,string orderDesc){
        this.wrapperPssNationalAccList = wrapPssList;
        this.compedVal = compedField;
        this.shipDate = shippingDate;
        this.uniquePO=uniqueIdentifier;
        this.shippingYear=shipYear;
         // *********** NCPSL-18096 starts************ 
         this.mapsapIdPoNumber=mapsapIdVsPoNumber;
         this.ordrDesc= orderDesc;                           
         // *********** NCPSL-18096 ends************ 
    }
    
    global List<Order> start(Database.BatchableContext BC){
        List<Order> objList= new List<Order>();
        System.debug('wrapperPssNationalAccList --->>>>  '+wrapperPssNationalAccList);
        for(GenerateNaccReportPSSOreder.wrapperPssNationalAcc lst : wrapperPssNationalAccList)
        {
            String text1='PSS'; //+poCount; Remove this logic as a part of MR 4.2 release (NCPSL-15708)
            String text2= shippingYear.substring(2, 4);
            String text3= uniquePO;                
           //poIdentifier=text1+' '+text2+' '+text3;  Changed for NCPSL-17850
           poIdentifier = text3;
            Integer qntyProd =0;
            
            for (GenerateNaccReportPSSOreder.wrapperProduct lstqty:lst.Product){
                
                orderitemaccount.add(lst.accId+'#'+lst.fgPricebookId+'#'+lstqty.Name+'#'+lstqty.Quantity);
                qntyProd=lstqty.Quantity;
            }                
            for(GenerateNaccReportPSSOreder.wrapperProduct tempProdPss: lst.Product)
            {
                if (tempProdPss.Basket==true){
                    baskProd.add(tempProdPss.Name);
                }
                else{
                    distProd.add(tempProdPss.Id);
                }
            }
            distProd.sort();
            
            if(qntyProd > 0){                    
                Order  orderObj = New Order();
                orderObj.PO_Order_Type__c= 'MOBI';
                orderObj.Type= 'Pre-Scheduled_Shipment_Order';
                orderObj.Ship_Date__c= date.valueOf(Shipdate);
                orderObj.Requested_Delivery_Date__c= date.valueOf(Shipdate); // Include this as a part of NCPSL-16209
                orderObj.Status= 'Draft';
                orderObj.CSA_Partner__c= csaPartner;
                orderObj.AccountId= lst.accId;
                orderObj.EffectiveDate= System.today();
                orderObj.Pricebook2Id=lst.fgPricebookId;
                // *********** NCPSL-18096 starts************ 
                orderObj.PoNumber=this.mapsapIdPoNumber.get(lst.SAPID); //poIdentifier;
                orderObj.Order_Description__c=this.ordrDesc;
                // *********** NCPSL-18096 ends************ 
                orderObj.Send_ASN__c = false; // Include this as a part of NCPSL-15708
                
                objList.add(orderObj);
                //poCount=poCount+1; Remove this logic as a part of MR 4.1 release (NCPSL-15708)
            }
            
        }
        
        this.objList.addAll(objList);       
        return this.objList;
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        insert scope;
        for(sObject s:scope)
        {
            this.objListFinal.add((Order)s);
        }
    }
    global void finish(Database.BatchableContext BC){
        BatchNaccPSSOrderItemCreation batchObj= new BatchNaccPSSOrderItemCreation(this.objListFinal,wrapperPssNationalAccList,uniquePO,compedVal,distProd,baskProd,ordrDesc);
        Database.executeBatch(batchObj, 100);
    }
    
}