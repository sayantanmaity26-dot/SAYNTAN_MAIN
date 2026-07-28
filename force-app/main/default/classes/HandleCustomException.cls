/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : December 13, 2023
* Group           : Exception Log Creations
* Class Name      : HandleCustomException
* Summary         : This HandleCustomException class is used to contain the logic and methods for to capture the Internal and External custom exceptions.
Custom log Exception class, primarily when an error occurs in the future, background apex jobs, flows, Per-Transaction Apex Limits, 
Force.com Platform Apex Limits, Static Apex Limits, System limit exception too many SQL queries 101, Too Many DML Statements: 151, 
Apex CPU Time Limit Exceeded, Too many Query rows, API exception.
********************************************************************************************************************************************************/            
/*
* Revision History : December 13, 2023 Cognizant Technology Solutions IT Team (created)

*/
public with sharing class HandleCustomException extends Exception  {
    
    public static void logException(exception e, string errorSource, string groupType, string recordId) {
        
        try {
            
            String stackTrace = e.getStackTraceString().substringBefore('\n');
            String className = stackTrace.substringAfter('.').substringBefore('.');	
            String methodName = stackTrace.substringBefore(':').substringAfter(className).substringAfter('.');
            
            //Governer Limit of executingQuery 
            String QueryLimit = '1. SOQL Queries used / SOQL Queries allowed: ' + Limits.getQueries() + '/' + Limits.getLimitQueries();
            String DMLimit = '2. Number of records queried so far /  Number allowed: ' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows();
            String DMLStat = '3. Number of DML statements used so far / Number allowed: ' +  Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements();   
            String CPUT = '4. Amount of CPU time (in ms) used so far / CPU usage time (in ms) allowed: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime();
            
            //Log information in object
            Exception_Log__c exc = new Exception_Log__c();
            exc.Governor_Limit_in_Executing_Code__c = String.format('{0}\n{1}\n{2}\n{3}', new List<string>{QueryLimit, DMLimit, DMLStat, CPUT});
            exc.Exception_Message__c = e.getMessage();
            exc.Exception_Type__c = e.getTypeName();
            exc.Line_Number__c = e.getLineNumber();
            exc.Stack_Trace__c = e.getStackTraceString();
            exc.Error_Source__c = errorSource;
            exc.Group_Type__c = groupType;
            exc.Record_Id__c = recordId;
            exc.Method_Name__c = methodName;
            exc.Class_Name__c = className;
            //add error in the list
            database.insert(exc);            
        } 
        catch(Exception ex){
            System.debug('Exception has occured! ' + ex.getMessage());
        }         
    } 
}