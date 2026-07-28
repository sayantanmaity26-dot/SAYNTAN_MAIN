/* 
 * Author      : Cognizant
 * Description : Created a Apex Batch Class which is used to update the order status to Ready to submit and  call the Apex Batch class for Order Automation. 
 * Sprint      : 5.5 Minor. 
 * Jira Ticket : NCPSL-18831.
*/
global class BatchOrderReadyToSubmit implements Database.Batchable<sObject>,database.stateful {
   public List<string> OrderId = new List<string>();
   public List<Order> OrderList = new List<Order>();
    public BatchOrderReadyToSubmit(List<string> OrderId){
        this.OrderId =OrderId;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {

        String query = 'SELECT Id,status,Order_Number__c,Account_Name__c FROM Order where Id IN : OrderId';
        return Database.getQueryLocator(query);
    }

   // Execute method
    global void execute(Database.BatchableContext BC, List<Order> scope) {
         for(Order obj : scope)
         {   
             obj.status = 'Ready to Submit';
             OrderList.add(obj);
         }

        if(OrderList.size() > 0){
            update OrderList;
        } 
    }   

    // Finish Method

    global void finish(Database.BatchableContext BC) {
        //new code end
       BatchOrderSubmitted batchObj= new  BatchOrderSubmitted(this.orderList);
       Database.executeBatch(batchObj, 1); 
    }
}