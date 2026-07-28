/* 
 * Author      : Cognizant
 * Description : Created a Apex Batch Class which is used to update the order status to Sending To SAP  for Order Automation.
 * Sprint      : 5.5 Minor. 
 * Jira Ticket : NCPSL-18831.
*/
global class BatchOrderSubmitted implements Database.Batchable<sObject>,database.stateful {
    public List<Order> orderList= new List<Order>();
    public OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress 
                                                 Where DisplayName = 'US: NCP Salesforce Admin'];
    
    public BatchOrderSubmitted(List<Order> orderLst){
        this.orderList = orderLst;
    }
    global List<Order> start(Database.BatchableContext BC) {
        if(!orderList.isEmpty()) {
			for(Order UpdateOrd :orderList)
        	{
                UpdateOrd.Status = 'Submit_Order';
               //system.debug('UpdateOrd detail' +UpdateOrd);
            	
        	}
        }
        return orderList;
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        update scope;
    }
    
    global void finish(Database.BatchableContext BC) {
        AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems from AsyncApexJob where Id =:BC.getJobId()];
        String labelvalue = System.Label.OrderAgingEmail;
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                if(orgWideEmail.size()>0){
                    mail.setOrgWideEmailAddressId(orgWideEmail.get(0).Id);
                }
        		String[] toAddresses = labelvalue.split(',');
        		//String[] toAddresses = new String[] {'arjun.acharya@nestle.com','tirthankar.dutta@nestle.com'};
                mail.setToAddresses(toAddresses);
                mail.setSubject('Orders are submitted successfully');                
                mail.setSaveAsActivity(false);
                mail.setHtmlBody('Orders are submitted successfully. Records processed ' + a.TotalJobItems + ' with '+ a.NumberOfErrors + ' failures.');
                Messaging.sendEmail(new Messaging.Email[] { mail });
    }

}