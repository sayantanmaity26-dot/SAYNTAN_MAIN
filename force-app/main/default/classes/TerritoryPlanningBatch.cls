/* Author      : Cognizant
* Sprint      : 5.2 Minor
* Description : Created a batch class to implement account ownership change after
*               terrirtory Planning Alignment Publishement 
* Jira Ticket : NCPSL-18759
*/
global class TerritoryPlanningBatch implements Database.Batchable<sObject> {
    
    public List<String> userEmailAddress = new List<String>{UserInfo.getUserEmail()};
        public OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress 
                                                     Where DisplayName = 'US: NCP Salesforce Admin'];
    // Start Method Body of Apex Batch Class.
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        // Dynamic query to Get all the account related to Alignment Publishment.
        String query = 'SELECT id,ownerid,New_Lead_Owner__c from Account where New_Lead_Owner__c!=null';
        
        return Database.getQueryLocator(query);
    }
    
    //Execute Menthod Body of Apex Batch Class.
    global void execute(Database.BatchableContext BC, List<Account> scope)
    {
        //Variable to store the record on which DML needs to be done 
        List<Account> AccountToUpdate = new List<Account>();
        List<AccountTeamMember> UpdateAccountTeamMemberList = new List<AccountTeamMember>();
        List<AccountTeamMember> ToBeDeleted = new List<AccountTeamMember>();
        
        //Stores Account Ids of the scope to use while querying over AccountTeamMember object
        Set<id> AccIdList = new Set<Id>();
        //Stores the id,record map of the account where current owner and new owner is same 
        Map<Id,Account> AccSameOwnMap = new Map<Id,Account>();
        
        //Declaring instance to create records AccountTeamMember record for lead 
        AccountTeamMember newLeadRecord;
        
        //for loop run on scope, to update the old account owner with new account owner
        //creates a record mapping for new Lead team member record
        for(Account acc : scope){
            
            //Initialisting new instance
            newLeadRecord = new AccountTeamMember();
            newLeadRecord.AccountId = acc.Id;
            newLeadRecord.TeamMemberRole = 'BDM';
            //Check for owner different from new owner
            if(acc.OwnerId != acc.New_Lead_Owner__c){
                
                //Creating new lead record for Accounts for owner Update                
                newLeadRecord.UserId = acc.New_Lead_Owner__c;
                //Updated Account Record with new Owner
                acc.ownerId = acc.New_Lead_Owner__c;
                
            }else if(acc.OwnerId == acc.New_Lead_Owner__c){        
                //Updating new lead record for no Account owner change
                newLeadRecord.UserId = acc.ownerId;                
                //Adding id and account record to store no owner update records for further processing
                AccSameOwnMap.put(acc.id,acc);
            }            
            
            AccIdList.add(acc.id);
            
            //adding lead team member record to updatelist            
            UpdateAccountTeamMemberList.add(newLeadRecord);
            
            //Updated New_Lead_Owner__c NULL
            acc.New_Lead_Owner__c = null;
            AccountToUpdate.add(acc);
        }        
        
        //fetch Team members of the accounts
        for(AccountTeamMember member : [Select id,userId,TeamMemberRole,AccountId 
                                        from AccountTeamMember 
                                        where AccountId in :AccIdList ]){
                                            if(member.TeamMemberRole != 'BDM' && !AccSameOwnMap.containsKey(member.AccountId)){
                                                member.id = null;
                                                UpdateAccountTeamMemberList.add(member);
                                            } else if(member.TeamMemberRole == 'BDM' 
                                                      && AccSameOwnMap.containsKey(member.AccountId)
                                                      && member.userId != AccSameOwnMap.get(member.AccountId).ownerId){
                                                          
                                                          ToBeDeleted.add(member);       
                                                      }                                            
                                        }
        
        if(!ToBeDeleted.isEmpty()){
            system.debug('ToBeDeleted--'+ToBeDeleted);
            delete ToBeDeleted;
        }
        
        if(!AccountToUpdate.isEmpty()){
            system.debug('AccountToUpdate--'+AccountToUpdate);
            Update AccountToUpdate;
        }
        
        if(!UpdateAccountTeamMemberList.isEmpty()){
            system.debug('UpdateAccountTeamMemberList--'+UpdateAccountTeamMemberList);
            Upsert UpdateAccountTeamMemberList;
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
            mail.setSubject('Lead Account Alignment activation completed');
            mail.setPlainTextBody('All Accounts have been updated according to the published Lead Account Alignment.');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }catch(Exception e){
            System.debug('An unexpected error has occurred at the time of mail sending : ' + e.getMessage());
        }
    }
}