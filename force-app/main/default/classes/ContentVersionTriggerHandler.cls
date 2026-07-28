/**
* Class Name: ContentVersionTriggerHandler
* Created By: Cognizant
* Created Date: 15/05/2024
* Last Modified:16/05/2024
* Requirement/Project Name: E2E Nestle
* Description:ContentVersionTriggerHandler trigger handler  class 
*/
public without sharing class ContentVersionTriggerHandler {
   /* 
    public static void afterInsertHandler(List<ContentVersion> contDocumentLst){
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentVersion itr :contDocumentLst){
            if(itr.Image_Category__c = true){
                linkedEntied.add(itr.ContentDocumentId);  
            }  
        }
        system.debug(linkedEntied);
        ContentDocumentLinkService.countTotalImage(linkedEntied);
    }
    public static void afterDeleteHandler(List<ContentVersion> contDocumentLst){
        Map<Id,Set<Id>> oppLst = new Map<Id,Set<Id>>();
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentDocumentLink itr :contDocumentLst){
            linkedEntied.add(itr.LinkedEntityId);
        }
        ContentDocumentLinkService.countTotalImage(linkedEntied); 
    }
    public static void afterUndeleteHandler(List<ContentVersion> contDocumentLst){
        Map<Id,Set<Id>> oppLst = new Map<Id,Set<Id>>();
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentDocumentLink itr :contDocumentLst){
            linkedEntied.add(itr.LinkedEntityId);
        }
        ContentDocumentLinkService.countTotalImage(linkedEntied);
    }*/
    public static void afterUpdateHandler(List<ContentVersion> contDocumentLst,Map<Id,ContentVersion> oldValMap){
        Set<Id> condocId = new Set<Id>();
        //List<String> ids = new List<String>();
        Map<Id,ContentVersion> mapContent = new Map<Id,ContentVersion>();
        Set<Id> linkedEntied = new Set<Id>();
        for(ContentVersion itr :contDocumentLst){
            if(oldValMap.get(itr.Id).Image_Category__c != itr.Image_Category__c){
                mapContent.put(itr.ContentDocumentId,itr);
                //ids.add(itr.ContentDocumentId);
                condocId.add(itr.ContentDocumentId);  
            }  
        }
        condocId = mapContent.keySet();
        //system.debug(ids);
        system.debug(condocId);
        if(!condocId.IsEmpty()){
            //List<ContentDocumentLink> contobj = [SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink where ContentDocumentId IN :condocId ];
            for(ContentDocumentLink itr :[SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink where ContentDocumentId IN :condocId ]){
                linkedEntied.add(itr.LinkedEntityId);  
            }
            if(!linkedEntied.IsEmpty()){
                ContentDocumentLinkService.countTotalImage(linkedEntied);
            }
        }
    }
}