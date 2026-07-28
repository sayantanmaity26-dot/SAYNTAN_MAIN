/**
* Class Name: TA_Checklist_TriggerHandler
* Created By: Cognizant
* Created On: 15/05/2024
* Requirement/Project Name: E2E Nestle
* Description: TA_Checklist trigger handler class
*/
Public without sharing class TA_Checklist_TriggerHandler {
    public static void triggerHandler() {
        if(Trigger.IsAfter && Trigger.IsInsert){
            TA_Checklist_Services.createAttchaments((List<TA_Checklist__c>)Trigger.New);
        }
    }
}