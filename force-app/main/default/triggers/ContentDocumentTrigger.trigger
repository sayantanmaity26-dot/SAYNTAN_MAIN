/**
* Class Name: ContentDocumentTrigger
* Created By: Cognizant
* Created Date: 07/01/2026
* Created as part of NCSPL-24209
*/
trigger ContentDocumentTrigger on ContentDocument (After delete) {
ContentDocumentTriggerHandler.handleAfterDelete(Trigger.old);
}