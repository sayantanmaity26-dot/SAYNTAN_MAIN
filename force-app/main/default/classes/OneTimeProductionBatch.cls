/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : December 14, 2023
* Group           : One Time Batch
* Class Name      : OneTimeProductionBatch
* Summary         : This Batchable class is used to contain the logic and methods for Existing record of production environment and Execute a batch 
					Apex from Developer Console uning Execute Anonymous Window.
********************************************************************************************************************************************************/            
/*
* Revision History : December 14, 2023 Cognizant Technology Solutions IT Team (created)

*/
public class OneTimeProductionBatch implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String strQuery = 'SELECT Id, SAP_Ext_ID__c, Account_Onboarding_Completed__c FROM Account Where Account_Type__c IN ('+'\''+'Onboarding in Process'+'\''+','+'\''+'SAP Account'+'\''+')';
        return Database.getQueryLocator(strQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> scope) {
        
        List<Account> accountList = new List<Account>();
        for(Account eachAccount: scope) {
            Account objAccount = new Account(); 
            objAccount.Id = eachAccount.Id;
            objAccount.Account_Onboarding_Completed__c = true;
            accountList.add(objAccount);
        }
        if(!accountList.isEmpty()) {
            Database.SaveResult[] srList = Database.update(accountList, false);
            List<SObject> objList = new List<SObject>();
            objList.addAll(accountList);
            //call generic method to create the exception log records
            createError(srList, objList,'One Time Batch');
        }
    }
    
    public void finish(Database.BatchableContext bc){

        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob
                            WHERE Id = :bc.getJobId()];
        //email functionality
        
    }
    
    //Method to create the Exception log record 
    public static void createError(List<Database.SaveResult> saveResults, List<SObject> objectList, String groupName){
        
        try{
            //exception object list
            List<Exception_Log__c> errorList = new List<Exception_Log__c>();
            for( integer i=0; i < saveResults.size(); i++ ){
                if (saveResults.get(i).isSuccess()) {
                    //add the code here if you want to do something in success case
                }//exception case
                else if(!saveResults.get(i).isSuccess()){
                    // Operation failed, so get all exception        
                    Database.Error dbError = saveResults.get(i).getErrors().get(0);
                    system.debug('Failed record id: '+ (String) objectList[i].get('Id'));
                    String recordId, recordName = '';
                    if(!objectList.isEmpty()){
                        recordId = (String) objectList[i].get('Id');
                        recordName = (String) objectList[i].get('Name');
                    }
                    //Log information in exception object
                    Exception_Log__c exc = new Exception_Log__c();
                    exc.Exception_Message__c =  dbError.getMessage();
                    exc.Stack_Trace__c = String.valueOf(dbError.getStatusCode());
                    exc.Error_Source__c = 'Internal Exception';
                    exc.Group_Type__c = groupName;
                    exc.Record_Id__c = recordId;
                    exc.Method_Name__c = 'Record Name:' + ' ' + recordName;
                    exc.Class_Name__c = 'OneTimeProductionBatch';
                    //add exception in the list
                    errorList.add(exc);       
                }
            }
            if (!errorList.isEmpty()) {
                insert errorList;
            }
        }catch(Exception e){
            System.debug('Exception has occured!! ' + e.getMessage());
        }
    }
}