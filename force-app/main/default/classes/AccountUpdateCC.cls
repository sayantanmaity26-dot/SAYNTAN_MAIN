/* Author      : Cognizant
* Sprint      : 5.2 Minor
* Description : Created a Apex Class which is used to call the Apex Batch class. 
* Jira Ticket : NCPSL-18759
*/
/*
public class AccountUpdateCC {
     
    @AuraEnabled
    public static Integer getAccounts(){
        AggregateResult getAccountCount = [Select count(id) AccountCount from account where New_Lead_Owner__c!=null ];
        Integer result =(Integer)getAccountCount.get('AccountCount');
        system.debug(result);
        return  result;
    }
     @AuraEnabled
    public static id callingBatchclass(){
        TerritoryPlanningBatch batchobj = new TerritoryPlanningBatch();
        Id jobId = Database.executeBatch(batchObj,500);  
        return jobId;        
    }
    
    @AuraEnabled
    public static Id resetAccountAlingmentPublish(){       
        ResetTerritoryPlanningPublishBatch resetBatchObj = new ResetTerritoryPlanningPublishBatch();
        Id jobId = Database.executeBatch(resetBatchObj,500);  
        return jobId;
    }
    
}
*/
public class AccountUpdateCC {

    @AuraEnabled
    public static Integer getAccounts(){
        Integer result = 0;
        List<AggregateResult> accounts = [SELECT count(id) AccountCount FROM Account WHERE New_Lead_Owner__c != null];

        if (!accounts.isEmpty()) {
            AggregateResult ar = accounts.get(0);
            Integer totalCount = (Integer) ar.get('AccountCount');

            List<Account> actualAccounts = [SELECT Id, OwnerId, New_Lead_Owner__c FROM Account WHERE New_Lead_Owner__c != null];

            for (Account acc : actualAccounts) {
                if (acc.OwnerId != acc.New_Lead_Owner__c) {
                    result++; // Increment count only if owners are different
                }
            }
        }

        System.debug('Count of Accounts with different owners: ' + result);
        return result;
    }

    @AuraEnabled
    public static Id callingBatchclass(){
        TerritoryPlanningBatch batchobj = new TerritoryPlanningBatch();
        Id jobId = Database.executeBatch(batchobj, 500);
        return jobId;
    }

    @AuraEnabled
    public static Id resetAccountAlingmentPublish(){
        ResetTerritoryPlanningPublishBatch resetBatchObj = new ResetTerritoryPlanningPublishBatch();
        Id jobId = Database.executeBatch(resetBatchObj, 500);
        return jobId;
    }
}