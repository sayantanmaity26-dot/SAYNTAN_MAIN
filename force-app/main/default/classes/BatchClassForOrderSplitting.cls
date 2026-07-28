global class BatchClassForOrderSplitting implements Database.Batchable<sObject>{
    
    public List<Order> orderList = new List<Order>();
    public Id submittedRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_Submitted_TAP_Order').getRecordTypeId();
    public static final string  SUBMITORDER='Submit_Order';
    
    public BatchClassForOrderSplitting(List<Order> orderLst){
        this.orderList = orderLst;            
    }
    
    global List<Order> start(Database.BatchableContext BC){  
        return this.orderList;
    }
    global void execute(Database.BatchableContext BC, List<Order> scope){
        for(Order tempOrd :scope)
        {
            
            tempOrd.Status = SUBMITORDER;
            tempOrd.Bypass_Submit_Order_Date_Time__c = System.now();
            //tempOrd.RecordTypeId = submittedRecTypeId;
            
        }
        //return orderList;
        update scope;
    }
    global void finish(Database.BatchableContext BC){
    }
    
}