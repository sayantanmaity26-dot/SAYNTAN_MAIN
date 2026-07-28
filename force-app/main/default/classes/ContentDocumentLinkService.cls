/**
* Class Name: ContentDocumentLinkService
* Created By: Cognizant
* Created Date: 15/05/2024
* Last Modified:16/05/2024
* Requirement/Project Name: E2E Nestle
* Description:ContentDocumentLink trigger handler service class 
*/
public without sharing class ContentDocumentLinkService {    
    public static void countTotalImage(Set<Id> lstIds){
        List<ContentDocumentLink> lstContentLink = [SELECT Id,LinkedEntityId,ContentDocumentId FROM ContentDocumentLink where LinkedEntityId =:lstIds];
        Set<Id> contentDocIds = new Set<Id>();
        Map<Id,Set<Id>> oppMapVsContentDoc = new Map<Id,Set<Id>>();
        for(ContentDocumentLink itr:lstContentLink){
            if(!oppMapVsContentDoc.containsKey(itr.LinkedEntityId)){
                Set<Id> contLst = new Set<Id>();
                for(ContentDocumentLink nxtitr:lstContentLink){
                    if(itr.LinkedEntityId == nxtitr.LinkedEntityId){
                        contLst.add(nxtitr.ContentDocumentId);
                    }
                }
                oppMapVsContentDoc.put(itr.LinkedEntityId,contLst);  
            }
            contentDocIds.add(itr.ContentDocumentId);
        }
        system.debug(contentDocIds);
        List<ContentVersion> contentVerlst = [SELECT ContentDocumentId,Id FROM ContentVersion WHERE Image_Category__c = true AND ContentDocumentId =:contentDocIds];
        List<Opportunity> oppLst = new List<Opportunity>();
        List<Opportunity> countOppLst = [SELECT Id,Total_Images__c From Opportunity where Id=:oppMapVsContentDoc.keySet()];
        system.debug(oppMapVsContentDoc.keySet());
        for(Opportunity itr:countOppLst){
            Integer count = 0;
            Set<Id> doclink = oppMapVsContentDoc.get(itr.Id);
            for(ContentVersion con:contentVerlst){
                if(doclink.contains(con.ContentDocumentId)){
                   count++; 
                }
            }
            if(itr.Total_Images__c != count){
            Opportunity obj =new Opportunity(Id=itr.Id,Total_Images__c=count);
            oppLst.add(obj);
        }
        }
        
        if(!oppLst.IsEmpty()){
            update oppLst;
        }
        
    }
}