/**
* Class Name: CustomLookupLwcController
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 3: AZDO-1456647
* Description:Controller class for the LWC Component.
*/
public without sharing class CustomLookupLwcController {
    // Method to fetch lookup search result   
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupData(string searchKey , string sObjectApiName, string accRecId) {    
        List < sObject > returnList = new List < sObject > ();
        string sQuery;
        string sWildCardText = '%' + searchKey + '%';
        If(SobjectApiName == 'Account'){
            sQuery = 'Select Id,Name,SAP_Ext_ID__c From ' + sObjectApiName + ' Where Name Like : sWildCardText OR SAP_Ext_ID__c LIKE : sWildCardText LIMIT 20';
        }else if(SobjectApiName == 'Opportunity'){
            sQuery = 'Select Id,Name,Install_Site__c,Account_Name_Apex__c,Note_SiteReadyForInstallaiotn__c From ' + sObjectApiName + ' Where Name Like : sWildCardText AND 	Site_Readiness_Status__c = true AND AccountId =: accRecId';   
        }
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
    
    // Method to fetch lookup default value 
    @AuraEnabled
    public static sObject fetchDefaultRecord(string recordId , string sObjectApiName) {
        string sRecId = recordId;    
        string sQuery = 'Select Id,Name From ' + sObjectApiName + ' Where Id = : sRecId LIMIT 1';
        for (sObject obj: database.query(sQuery)) {
            return obj;
        }
        return null;
    }
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchOrderData(string oppId) {    
        List < sObject > returnList = new List < sObject > ();
        string sQuery = 'Select Id,Order_Number__c,SAP_Ext_Id__c,Requested_Delivery_Date__c,Tolabel(status),Confirm_Delivery__c from Order'+' Where OpportunityId =: oppId';   
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchQuoteData(string oppId) {    
        List < sObject > returnList = new List < sObject > ();
        string sQuery = 'Select Id,QuoteNumber,Name,Quote_Type__c,status,Synced_with_Portal__c,Grand_Total__c from Quote'+' Where OpportunityId =: oppId';   
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
    @AuraEnabled
    public static list<sObject> fetchOppData(string oppId) {    
        List < sObject > returnList = new List < sObject > ();
        string sQuery = 'Select Id,Install_Site__c,Account_Name_Apex__c,Name,Pending_Installation_Date__c,Pending_Training_Date__c,Virtual_Training_Type__c,Note_SiteReadyForInstallaiotn__c from Opportunity'+' Where Id =: oppId';   
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
    @AuraEnabled
    public static void updateInstallDate(string oppId, String installDate , String dateFieldName) {    
        
        Opportunity obj;
        if(dateFieldName =='Install'){
            obj =  new opportunity(Id=oppId,Pending_Installation_Date__c = String.isBlank(installDate)? null : Date.valueOf(installDate));
        }else{
            obj =  new opportunity(Id=oppId,Pending_Training_Date__c = String.isBlank(installDate)? null : Date.valueOf(installDate));
        }
        try{
            update obj;
        } catch (Exception e) {
            string errorMessage = e.getDmlMessage(0) == null ? e.getMessage() : e.getDmlMessage(0);
            system.debug('####catch DML Exception errorMessage: ' + errorMessage);
            system.debug('####catch DML Exception e.getDmlStatusCode: ' +e.getDmlStatusCode(0));
            throw new AuraException(errorMessage);
        }
    }
    @AuraEnabled
    public static void updateInstallationNote(string oppId, String installNote) {    
        Opportunity obj =  new opportunity(Id=oppId,Note_SiteReadyForInstallaiotn__c = installNote);
        try{
            update obj;
        } catch (Exception e) {
            string errorMessage = e.getDmlMessage(0) == null ? e.getMessage() : e.getDmlMessage(0);
            system.debug('####catch DML Exception errorMessage: ' + errorMessage);
            system.debug('####catch DML Exception e.getDmlStatusCode: ' +e.getDmlStatusCode(0));
            throw new AuraException(errorMessage);
        }
    }
    @AuraEnabled
    public static Map<ID, ContentVersion> getRelatedFilesByRecordId(String recordId) {
        // Get record file IDs        
        List<ContentDocumentLink> files = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId];
        List<ID> fileIDs = new List<ID>();
        for (ContentDocumentLink docLink : files) {
            fileIDs.add(docLink.ContentDocumentId);
        }
        List<String> extension = new List<String>{'png','jpg'};
            List<ContentVersion> docs = [SELECT Id,ContentDocumentId, FileExtension, Title , Photo_Status__c 
                                         FROM ContentVersion WHERE ContentDocumentId IN : fileIDs AND FileExtension IN:extension AND Image_Category__c = TRUE ];
        Map<ID, ContentVersion> mapIdTitle = new Map<ID, ContentVersion>();
        for (ContentVersion docLink : docs) {
            mapIdTitle.put(docLink.ContentDocumentId, docLink);
        }
        if(mapIdTitle.IsEmpty())
            return null;
        return mapIdTitle;
    }
    @AuraEnabled
    public static Map<ID, ContentVersion> getChecklistRelatedFilesByRecordId(String recordId) {
        List<ContentDocumentLink> files = new List<ContentDocumentLink>();
        Map<ID, ContentVersion> mapIdTitle = new Map<ID, ContentVersion>();
        List<ID> fileIDs = new List<ID>();
        Set<Id> taIds = new Set<Id>();
        
        List<TA_Checklist__c> taChecklist = [SELECT Id FROM TA_Checklist__c Where Opportunity__c =:recordId AND Signing_Status__c ='Completed'];
        
        for(TA_Checklist__c obj :taChecklist){
            taIds.add(obj.Id);
        }
        // Get record file IDs 
        if(!taIds.Isempty()){
            files = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :taIds];  
            
            for (ContentDocumentLink docLink : files) {
                fileIDs.add(docLink.ContentDocumentId);
            }
            //List<String> extension = new List<String>{'png','jpg'};
            List<ContentVersion> docs = [SELECT Id,ContentDocumentId, FileExtension, Title , Photo_Status__c 
                                         FROM ContentVersion WHERE ContentDocumentId IN : fileIDs AND Ta_Checklist__c = FALSE ];
            
            for (ContentVersion docLink : docs) {
                mapIdTitle.put(docLink.ContentDocumentId, docLink);
            }
            
        }
        if(mapIdTitle.IsEmpty())
            return null;
        return mapIdTitle;
    }
    @AuraEnabled
    public static void updatePhotoStatus(String contentId ,String status){
        ContentVersion obj= new ContentVersion(Id = contentId,Photo_Status__c= status);
        update obj;
    }
    
    @AuraEnabled
    public static void updateVirtualTraining(string oppId, List<String> virtualType) {    
        String virtualtypeString='';  
        for(String s:virtualType){
            virtualtypeString = virtualtypeString +s+';';
        }
        virtualtypeString = virtualtypeString == '' ? null:virtualtypeString.Substring(0,virtualtypeString.length()-1);
        Opportunity obj =  new opportunity(Id=oppId,Virtual_Training_Type__c = virtualtypeString);
        try{
            update obj;
        } catch (Exception e) {
            string errorMessage = e.getDmlMessage(0) == null ? e.getMessage() : e.getDmlMessage(0);
            system.debug('####catch DML Exception errorMessage: ' + errorMessage);
            system.debug('####catch DML Exception e.getDmlStatusCode: ' +e.getDmlStatusCode(0));
            throw new AuraException(errorMessage);
        }
    }
}