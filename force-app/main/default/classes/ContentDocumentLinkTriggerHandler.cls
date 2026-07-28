/**
* Class Name: ContentDocumentLinkTriggerHandler
* Created By: Cognizant
* Created Date: 15/05/2024
* Last Modified:16/05/2024
* Requirement/Project Name: E2E Nestle
* Description:ContentDocumentLinkTrigger trigger handler  class 
*/
public without sharing class ContentDocumentLinkTriggerHandler {
    public static void afterInsertHandler(List<ContentDocumentLink> contDocumentLst){
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentDocumentLink itr :contDocumentLst){
            linkedEntied.add(itr.LinkedEntityId);
        }
        system.debug(linkedEntied);
        ContentDocumentLinkService.countTotalImage(linkedEntied);
    }
    /*
    public static void afterDeleteHandler(List<ContentDocumentLink> contDocumentLst){
        Map<Id,Set<Id>> oppLst = new Map<Id,Set<Id>>();
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentDocumentLink itr :contDocumentLst){
            linkedEntied.add(itr.LinkedEntityId);
        }
        ContentDocumentLinkService.countTotalImage(linkedEntied); 
    }
    public static void afterUndeleteHandler(List<ContentDocumentLink> contDocumentLst){
        Map<Id,Set<Id>> oppLst = new Map<Id,Set<Id>>();
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentDocumentLink itr :contDocumentLst){
            linkedEntied.add(itr.LinkedEntityId);
        }
        ContentDocumentLinkService.countTotalImage(linkedEntied);
    }*/
}