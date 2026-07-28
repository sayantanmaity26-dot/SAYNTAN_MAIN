/*  
  * Author      : Cognizant
  * Description : Created a Apex Class which is used to call the Apex Batch class for Order Automation. 
  * Sprint      : 5.5 Minor. 
  * Jira Ticket : NCPSL-18831.
*/

public class OrderController {

@AuraEnabled
    public static List<Order> getOrders(){
 
        List<Order> OrderList = [Select id,Account_Name__c,Salesforce_Order_Number__c,Order_Number__c,Tolabel(Status),
        Tolabel(Type),Order_Date_Time__c,Requested_Delivery_Date__c,Account.SAP_Ext_ID__c,Time_hrs_Since_Order_was_Submitted__c,Grand_Total__c,Total_Items__c
        From Order where (EffectiveDate = LAST_N_DAYS:7)  AND (SAP_Ext_Id__c=Null)
        AND (Tolabel(status) in ('Sending to SAP','Submitted','Created','In Preparation'
                                 ,'Shipped/Retrieved','Invoiced',''))];    
    if(OrderList.isEmpty()){
        return null;
        }
            return OrderList;
    
    }
    @AuraEnabled
    public static List<Order> getorderfilter(Date OrderDateFrom,Date OrderDateTo,List<String> Orderstatus){

        List<Order> OrderList =[Select id,Account_Name__c,Salesforce_Order_Number__c,Order_Number__c,Tolabel(Status),
        Tolabel(Type),Order_Date_Time__c,Requested_Delivery_Date__c,Account.SAP_Ext_ID__c,Time_hrs_Since_Order_was_Submitted__c,Grand_Total__c,Total_Items__c
        From Order where (EffectiveDate >= :(OrderDateFrom) and EffectiveDate <= :(OrderDateTo))  AND (SAP_Ext_Id__c=Null)
        AND (Tolabel(status) IN:Orderstatus) Order by EffectiveDate DESC];
        if(OrderList.isEmpty()){
        return null;
        }

        return OrderList;
    }
    @AuraEnabled
    public static void CallingBatchclass(List<String> OrderId){
        CallingReadyToSubmitBatch(OrderId);
    }
    public static void CallingReadyToSubmitBatch(List<String> OrderId)
    {
        BatchOrderReadyToSubmit batchObj= new  BatchOrderReadyToSubmit(OrderId);
        Database.executeBatch(batchObj, 100);
    } 
}