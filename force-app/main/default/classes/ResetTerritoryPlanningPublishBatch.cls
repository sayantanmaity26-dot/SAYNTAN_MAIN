/* Author      : Cognizant
* Sprint      : 5.2 Minor
* Description : Created a batch class to RESET account ownership change after
*               terrirtory Planning Alignment Publishement 
* Jira Ticket : NCPSL-18759
*/
global class ResetTerritoryPlanningPublishBatch implements Database.Batchable<sObject> {
    
    public List<String> userEmailAddress = new List<String>{UserInfo.getUserEmail()};
    public OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress 
                                                 Where DisplayName = 'US: NCP Salesforce Admin'];
    // Start Method Body of Apex Batch Class.
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        // Dynamic query to Get all the account related to Alignment Publishment.
        String query = 'SELECT id,New_Lead_Owner__c from Account where New_Lead_Owner__c!=null';     
        return Database.getQueryLocator(query);
    }
    
    //Execute Method Body of Apex Batch Class.
    global void execute(Database.BatchableContext BC, List<Account> scope)
    {
        //Variable to store the record on which DML needs to be done 
        List<Account> AccountToUpdate = new List<Account>();
        
        //for loop run on scope, to update Reset published accounts
        for(Account acc : scope){            
            //Updated New_Lead_Owner__c NULL
            acc.New_Lead_Owner__c = null;
            AccountToUpdate.add(acc);
        }       
                
        if(!AccountToUpdate.isEmpty()){
            Update AccountToUpdate;
        }        
    }
    
    
    //Finished Method Body of Apex Batch Class.
    global void finish(Database.BatchableContext BC) {
        //To do
        try {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(orgWideEmail.size()>0){
                    mail.setOrgWideEmailAddressId(orgWideEmail.get(0).Id);
                }
        mail.setToAddresses(userEmailAddress);
        mail.setSubject('Lead Account Alignment reset completed');
        mail.setPlainTextBody('Accounts have been reset successfully!');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }catch(Exception e){
            System.debug('An unexpected error has occurred at the time of mail sending : ' + e.getMessage());
        }
        
    }
}