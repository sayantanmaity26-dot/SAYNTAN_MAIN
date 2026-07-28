trigger TA_Checklist_Trigger on TA_Checklist__c (after insert) {
if(!GlobalUtilities.triggerBypassUser('TA_Checklist_Trigger')){
    TA_Checklist_TriggerHandler.triggerHandler();
  }
}