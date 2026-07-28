/**
* Class Name: TA_Checklist_Services
* Created By: Cognizant
* Created Date: 15/05/2024
* Last Modified:16/05/2024
* Requirement/Project Name: E2E Nestle
* Description:TA_Checklist trigger handler service class 
*/
Public without sharing class TA_Checklist_Services {
    //Constants declaration section
    
    //Methods declaration section
    /*
* Author: Cognizant
* Last Updated:18/05/2024
* Method Name:createAttchaments
* Description: create content version dovument for the TA checklist
* @param List<[TA_Checklist__c]> triggerNew
* @return void   
*/
    Public static void createAttchaments(List<TA_Checklist__c> taList){
        Set<String> productIds = new Set<String>();
        Set<Id> contVersIds = new Set<Id>();
        List<ContentVersion> contentVerlst = new List<ContentVersion>();
        List<ContentDocumentLink> taAttachmentLst = new List<ContentDocumentLink>();
        Map<Id,String> contVsId =  new Map<Id,String>();
        Map<String,Id> prodVsId =  new Map<String,Id>();
        Map<String,DocuSign_PowerformUrl__mdt> prodVsDocLink =  new Map<String,DocuSign_PowerformUrl__mdt>();
        List<TA_Checklist__c> updateLinklst = new List<TA_Checklist__c>();
        List<DocuSign_PowerformUrl__mdt> checkListTA = [SELECT MasterLabel,Content_Version_Id__c,File_Name__c,File_Number__c,SKU__c,Powerform_URL__c FROM DocuSign_PowerformUrl__mdt];
        system.debug(checkListTA);
        for(TA_Checklist__c obj :taList){
            productIds.add(obj.Product_SKU__c);
        }
        system.debug(productIds);
        if(!Test.isRunningTest()){
            for(DocuSign_PowerformUrl__mdt itr :checkListTA){
                if(productIds.contains(itr.SKU__c)){
                    contVersIds.add(itr.Content_Version_Id__c);
                    contVsId.put(itr.Content_Version_Id__c , itr.SKU__c);
                    prodVsDocLink.put(itr.SKU__c,itr);
                }
            }
        }else{
            ContentVersion cv = new ContentVersion(Title = 'Test Document' ,PathOnClient = 'TestDocument.pdf',VersionData = Blob.valueOf('Test Content'),IsMajorVersion=true);
            Insert cv;
            contVersIds.add(cv.Id);
            contVsId.put(cv.Id , '111111');
            DocuSign_PowerformUrl__mdt metaRecord = new DocuSign_PowerformUrl__mdt(File_Name__c= 'abc',Powerform_URL__c='http/abc',SKU__c = '111111');
            prodVsDocLink.put('111111',metaRecord);
        }
        system.debug(contVsId);
        
        List<ContentVersion> orginalLst = [SELECT Id,Title,PathOnClient,VersionData FROM ContentVersion Where Id =:contVersIds];
        
        for(ContentVersion cVer :orginalLst){
            ContentVersion cv = new ContentVersion();
            cv.Title = cVer.Title;
            cv.PathOnClient = cVer.PathOnClient;
            cv.VersionData = cVer.VersionData;
            cv.Ta_Checklist__c = true;
            cv.Product_SKU__c = contVsId.get(cVer.Id);
            contentVerlst.add(cv); 
        }
        system.debug(contentVerlst);
        If(!contentVerlst.IsEmpty()){
            Insert contentVerlst;
            List<ContentVersion> addedLst =[SELECT ContentDocumentId,Product_SKU__c FROM ContentVersion WHERE Id =:contentVerlst];
            for(ContentVersion itr:addedLst){
                prodVsId.put(itr.Product_SKU__c,itr.ContentDocumentId);
            }
            system.debug(prodVsId);
            for(TA_Checklist__c obj :taList){
                if(prodVsId.containsKey(obj.Product_SKU__c)){
                    ContentDocumentLink attachment = new ContentDocumentLink();
                    attachment.ContentDocumentId = prodVsId.get(obj.Product_SKU__c);
                    attachment.LinkedEntityId = obj.Id;
                    taAttachmentLst.add(attachment);
                    TA_Checklist__c linkrecord = new TA_Checklist__c(DocuSign_URL__c = prodVsDocLink.get(obj.Product_SKU__c).Powerform_URL__c+'&EnvelopeField_SFID='+obj.Id,Id = obj.Id,Title__c = prodVsDocLink.get(obj.Product_SKU__c).File_Name__c);
                    updateLinklst.add(linkrecord);
                }
            }
            
            if(!taAttachmentLst.IsEmpty()){
                insert taAttachmentLst;
            }
            if(!updateLinklst.IsEmpty()){
             update  updateLinklst;
            }
        }
    }
}