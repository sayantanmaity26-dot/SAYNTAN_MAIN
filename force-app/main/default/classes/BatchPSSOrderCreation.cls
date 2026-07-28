/*
 * @Author: 		Cognizant
 * @Date Created: 	21/08/2021
 * @Description:	This Apex class is introduced inorder to create Orders in an Asynchronous method/way. 
 * 					This batch class is being called from "createOrderDetails" method of "GenerateReportPSSOrder"
 * 					class. Under the default constructor we are assigning the value of the input parameter in a 
 * 					variable. Then under the start method we are preparing the data for order creation and in 
 * 					execute method we are inserting those data into Order object. Calling another batch 
 * 					(BatchPSSOrderItemCreation) class from the finish method to create order product.
 * @Last Modified   13/09/2021 NCPSL-15611
 * @Last Modified   12/16/2021 NCPSL-16209 
 */

global class BatchPSSOrderCreation implements Database.Batchable<sObject>,database.stateful{
    
    public List<GenerateReportPSSOrder.wrapperPss> wrapperPssList = new List<GenerateReportPSSOrder.wrapperPss>();
    public List<Order> objList= new List<Order>();
    public List<Order> objListFinal= new List<Order>();
    public String csaPartner = System.Label.CSA_Partner;
    public String poIdentifier='';
    //public Integer poCount=1; Remove this logic as a part of MR 4.1 release (NCPSL-15610)
    public List<String> orderitemaccount = new List<String>();
    public List<String> distKitName = new List<String>();
    //*******NCPSL-18553 starts   
    public string ordrDesc='';
     //*******NCPSL-18553 ends   
     private Id fgPricebookId;
    
     public BatchPSSOrderCreation(List<GenerateReportPSSOrder.wrapperPss> wrapPssList,string orderDescSeasonal){
        //*******NCPSL-18553 starts  
       this.wrapperPssList = wrapPssList;            
       this.ordrDesc=orderDescSeasonal;
        //*******NCPSL-18553 ends         
         try{
              // fgPricebookName = 'FS USD USA List PriceFG';
                    fgPricebookId = [SELECT Id FROM Pricebook2 WHERE Name = 'FS USD USA List PriceFG' AND IsActive=true LIMIT 1].Id;
 
         }catch (Exception e){
             throw new AuraHandledException('not found');
         }
 
             
         }
       
    
    
    global List<Order> start(Database.BatchableContext BC){  
        List<Order> orderobjList= new List<Order>();
        if(wrapperPssList!=null && wrapperPssList.size()> 0)
        {            
            for(GenerateReportPSSOrder.wrapperPss lst : wrapperPssList)
            {
                String text1='PSS'; //+poCount; Remove this logic as a part of MR 4.1 release (NCPSL-15610)
                String text2=lst.PromoSeason.substring(0,4);
                String text3=lst.Year.substring(2, 4);
                String text4=lst.UniquePO;
                //poIdentifier=text1+' '+text2+text3+' '+text4;
                //poIdentifier=text2+text3+' '+text1+' '+text4;   Changed for NCPSL-17850
                poIdentifier = text4;
                Integer qntyKit =0;
                for (GenerateReportPSSOrder.wrapperVenue lstqty:lst.Kit){
                    orderitemaccount.add(lst.AccId+'#'+lstqty.kitName+'#'+lstqty.kitQuantity);
                    qntyKit=lstqty.kitQuantity;
                }
                
                if(distKitName.isEmpty()){
                    distKitName.addall(lst.KitColumn);  
                }
                
                if(qntyKit > 0){                    
                    Order  orderObj = New Order();
                    orderObj.PO_Order_Type__c= 'MOBI';
                    orderObj.Type= 'Pre-Scheduled_Shipment_Order';
                    orderObj.Ship_Date__c= lst.Shipdate;
                    orderObj.Requested_Delivery_Date__c= lst.Shipdate; // Include this as a part of NCPSL-16209
                    orderObj.Status= 'Draft';
                    orderObj.CSA_Partner__c= csaPartner;
                    orderObj.AccountId= lst.AccId;
                    orderObj.EffectiveDate= System.today();
                    //orderObj.Pricebook2Id= lst.AccPricebook;
                   orderObj.Pricebook2Id= System.Label.FS_USD_USA_List_PriceFG;
                       // Query to get the FG pricebook ID
                     /*if (lst.AccPricebook == fgPricebookId) {
                        orderObj.Pricebook2Id = fgPricebookId;
                    } else {
                        // Log or handle the case where the pricebook does not match the FG pricebook
                        System.debug('Invalid pricebook ID: ' + lst.AccPricebook);
                        continue;  // Skip this iteration and move to the next
                    }*/
                    orderObj.PoNumber=poIdentifier;
                    orderObj.Send_ASN__c = false; // Include this as a part of NCPSL-15611
                    //*******NCPSL-18553 starts  
                    orderObj.Order_Description__c=this.ordrDesc;
                       //*******NCPSL-18553 ends  
                    
                    orderobjList.add(orderObj);
                   // poCount=poCount+1; Remove this logic as a part of MR 4.1 release (NCPSL-15610)
                }
                
            }
        }
        this.objList.addAll(orderobjList);
        return this.objList;
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        insert scope;  
        for(sObject s:scope)
        {
           this.objListFinal.add((Order)s); 
        }
        for(Order odr:objListFinal)
       {
            system.debug('poIdentifier odr:'+odr.PoNumber);
       }
        
    }
    global void finish(Database.BatchableContext BC){
        //*******NCPSL-18553 starts   
        BatchPSSOrderItemCreation batchObj= new  BatchPSSOrderItemCreation(this.objListFinal,wrapperPssList,this.ordrDesc);
          //*******NCPSL-18553 ends   
        Database.executeBatch(batchObj, 100);        
    }
    
}