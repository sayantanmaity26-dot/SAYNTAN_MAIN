/*
 * @Author: 		Cognizant
 * @Date Created: 	05/07/2021
 * @Description:	Class is used in the GenerateNaccPSSReport.helper aura.  Class is responsible for generating
 *                  the National account PSS Order report and Order creation.
 * @Last Modified   13/12/2021 NCPSL-15708
 */

public class GenerateNaccReportPSSOreder {
    
    /* 
    * @ Author: 		Cognizant
     * @ Date Created: 	05/07/2021
    * @ Description: This below method is used to processed the data for National Account PSS order report.
    * @ Input Parameters : 
    * @ product - It is a String type variable and this parameter's value is passing from 
    * 			   GenerateNaccPSSReport.helper aura. This parameters contains all the product details.     
    * @ accountdtls - It is a String type variable and this parameter's value is passing from 
    * 			   GenerateNaccPSSReport.helper aura. This parameters contains all the account details.   
    * @ Output : This method returns a list of wrapper which contains all the product and account details.
    */
   
   @AuraEnabled
   public static List<wrapperPssNationalAcc> fetchPSSOrderData(String product,String accountdtls)
   {
       List<wrapperPssNationalAcc> pssdata ;
       List<wrapperProduct> prodRecord = (List<wrapperProduct>) JSON.deserialize(product, List<wrapperProduct>.class);      
       List<wrapperPssNationalAcc> wrapperPssList = (List<wrapperPssNationalAcc>) JSON.deserialize(accountdtls, List<wrapperPssNationalAcc>.class);
       if(wrapperPssList!= null && !wrapperPssList.isEmpty() && prodRecord!= null && !prodRecord.isEmpty()){
           pssdata = getAccDetailsWithProd(wrapperPssList,prodRecord);
       }
       return pssdata;
       
   }    
   
   private static List<wrapperPssNationalAcc> getAccDetailsWithProd(List<wrapperPssNationalAcc> accdata,List<wrapperProduct> productdata){
       
       for(wrapperPssNationalAcc objAccdata:accdata){
           objAccdata.Product = productdata;
           objAccdata.fgPricebookId=System.Label.FS_USD_USA_List_PriceFG;//added as per the NCPSL-23270
       }
       return accdata;
   }
   
   
   public class wrapperPssNationalAcc{
       @AuraEnabled public Id accId{get;set;}
       @AuraEnabled public string fgPricebookId{get;set;}
       @AuraEnabled public string accBanner{get;set;}
       @AuraEnabled public string accFSM{get;set;}
       @AuraEnabled public string accName{get;set;}
       @AuraEnabled public string accNCPStatus{get;set;}
       @AuraEnabled public string accSegment{get;set;}
       @AuraEnabled public string accUpdateStatus{get;set;}
       @AuraEnabled public string SAPID{get;set;}
       @AuraEnabled public List<wrapperProduct> Product {get;set;} 
   }
   
   public class wrapperProduct{
       @AuraEnabled public Id Id{get;set;}
       @AuraEnabled public string SKU{get;set;}
       @AuraEnabled public string Name{get;set;}
       @AuraEnabled public Integer Quantity{get;set;}
       @AuraEnabled public Boolean Basket{get;set;}
   }
   
   public class wrapperBasket
   {
       @AuraEnabled public string ProdName{get;set;}
       @AuraEnabled public Integer ProdQuantity{get;set;}
       public wrapperBasket(string ProdName,Integer ProdQuantity)
       {
           this.ProdName=ProdName;
           this.ProdQuantity=ProdQuantity;
       }
   }
   
   public class PricebookDetails{
       
       public Id peicebookEntryId{get;set;}
       public String amount{get;set;}
       
       public pricebookDetails(Id peicebookEntryId,String amount)
       {
           this.peicebookEntryId=peicebookEntryId;
           this.amount=amount;
       }
   }
   
    /*
    * @ Author: 		Cognizant
     * @ Date Created: 	05/07/2021
    * @ Description: This below method is used to Create the orders for National Account PSS.
    * @ Input Parameters : 
    * @ orderParameter - It is a string type parameter which contains all the product and account details. 
    * 					  Passing from GenerateNaccPSSReport.helper aura.     
    * @ compedField - It is a string type parameter having comped value. Passing from GenerateNaccPSSReport.helper aura.
    * @ shippingDate - It is a string type parameter having order Ship date value. Passing from 
    * 					GenerateNaccPSSReport.helper aura. 
    * @ uniqueIdentifier - It is a string type parameter having Unique PO value. Passing from 
    * 					GenerateNaccPSSReport.helper aura.
    * @ shipYear - It is a string type parameter having order Ship Year value. Passing from 
    * 					GenerateNaccPSSReport.helper aura.
    * @ Output : void
    * @Description : The below method is used to create Orders in an Asynchronous method/way.
    *                 We are calling new batch class  "BatchNaccPSSOrderCreation" from below 
    *                 method to create orders 4.2 Sprint 1 for NCPSL-15708. 
    */
   // *********** NCPSL-18096 starts************ 
   @AuraEnabled
   public static void orderCreation(String orderParameter,String compedField,String shippingDate,String uniqueIdentifier,String shipYear,string sapidvsponumber,string orderDesc)
   {  
    //mapsapIdvsPoNumber
       Map<string,string> mapsapIdvsPoNumber=parseSAPIdandPONumber(sapidvsponumber);         
       List<wrapperPssNationalAcc> wrapperList = (List<wrapperPssNationalAcc>) JSON.deserialize(orderParameter, List<wrapperPssNationalAcc>.class);               
       BatchNaccPSSOrderCreation batchObj= new BatchNaccPSSOrderCreation(wrapperList,compedField,shippingDate,uniqueIdentifier,shipYear,mapsapIdvsPoNumber,orderDesc);
       Database.executeBatch(batchObj, 100);
   }   
   @AuraEnabled    
   public static Map<string,string> parseSAPIdandPONumber(string sapidvsponumber)
    {
        Map<string,string> mapsapidVsPoNumber=new Map<string,string>();       
        if(string.isNotBlank(sapidvsponumber)){
            List<String> lstSapvsPoNumber=(List<String>)JSON.deserialize(sapidvsponumber,List<String>.class);          
            if(lstSapvsPoNumber!=null && !lstSapvsPoNumber.isEmpty())
            {
                for(string strSapPoNumber:lstSapvsPoNumber){
                    List<string> strSAPIdPo=strSapPoNumber.split('#');
                    if(!mapsapidVsPoNumber.containsKey(strSAPIdPo[0]))
                    // Adding this as a part of NCPSL-18824
                    if(strSAPIdPo.size()>1){
                        mapsapidVsPoNumber.put(strSAPIdPo[0],strSAPIdPo[1]);
                    }else{
                    mapsapidVsPoNumber.put(strSAPIdPo[0],' ');
                    }
                //End of NCPSL-18824
                }
            }
        }
        return  mapsapidVsPoNumber;  
        
    }
   //*********** NCPSL-18096 ends************ 
}