/**
*    @author :  Cognizant Technology solutions  
*    @description : Created as part of NCPSL-23719
*	@createdBy: oct 25, 2025
           
*/
public with sharing class FileUploadController {

    public class FileUploadWrapper {
        @AuraEnabled public String fileName { get; set; }
        @AuraEnabled public String documentId { get; set; } 
        @AuraEnabled public Boolean imageStatus { get; set; }  
        @AuraEnabled public String attachmentType { get; set; }
    }
    
    @AuraEnabled
    public static void uploadFilesBatch(String recordId, String fileWrappersJson) {
        List<FileUploadWrapper> fileWrappers = (List<FileUploadWrapper>) JSON.deserialize(
            fileWrappersJson, 
            List<FileUploadWrapper>.class
        );

        Map<String, String> labelToApiMap = new Map<String, String>();
        for (Schema.PicklistEntry entry : ContentVersion.Attachment_Type__c.getDescribe().getPicklistValues()) {
            labelToApiMap.put(entry.getLabel(), entry.getValue());
        }
         //Added venue_open_date__c as part of NCPSL-24380
        Venue__c venue = [
            SELECT Id, Name, Image_1__c, Image_2__c, Image_3__c, Image_Uploaded__c,venue_open_date__c
            FROM Venue__c WHERE Id = :recordId LIMIT 1 
        ];
        
        List<ContentVersion> versionsToUpdate = new List<ContentVersion>();
        List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();

        Map<String, FileUploadWrapper> docIdToFileWrapperMap = new Map<String, FileUploadWrapper>();

        Set<String> contentDocIds = new Set<String>();
        for (FileUploadWrapper fileWrapper : fileWrappers) {
            contentDocIds.add(fileWrapper.documentId); 
            docIdToFileWrapperMap.put(fileWrapper.documentId, fileWrapper);
        }

       
        Map<String, ContentVersion> latestVersions = new Map<String, ContentVersion>();
        // Added title as part of NCPSL-24511
        for(ContentVersion cv : [
            SELECT Id, ContentDocumentId,Title 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocIds 
            ORDER BY CreatedDate DESC
        ]){
           
            if(!latestVersions.containsKey(cv.ContentDocumentId)){
                latestVersions.put(cv.ContentDocumentId, cv);
            }
        }

        for (String contentDocId : contentDocIds) {
            FileUploadWrapper fileWrapper = docIdToFileWrapperMap.get(contentDocId);
            ContentVersion latestCV = latestVersions.get(contentDocId);

            if (latestCV == null) {
                System.debug('Error: No ContentVersion found for ContentDocumentId ' + contentDocId);
                continue; 
            }

            String attachmentType = fileWrapper.attachmentType;
            String apiValue = labelToApiMap.get(attachmentType);

            if (apiValue == null) {
                
                throw new AuraHandledException('Invalid attachment type: ' + attachmentType);
            }
            
            if (fileWrapper.imageStatus == true) { 
                if (attachmentType == 'Exterior Front of Location' && venue.Image_1__c != null) {
                    deleteContentDocument(venue.Image_1__c);
                    venue.Image_1__c = null;
                } else if (attachmentType == 'Approach to the Location' && venue.Image_2__c != null) {
                    deleteContentDocument(venue.Image_2__c);
                    venue.Image_2__c = null;
                } else if (attachmentType == 'Actual Functioning Execution of the Location' && venue.Image_3__c != null) {
                    deleteContentDocument(venue.Image_3__c);
                    venue.Image_3__c = null;
                }
            }

           //added 'SBUX Compliance ' prefix to title as  part of NCPSL-24511
            ContentVersion cv = new ContentVersion(
                Id = latestCV.Id,
                Title='SBUX Compliance '+latestCV.Title,
                Attachment_Type__c = apiValue,
                File_Category__c = attachmentType,
                Venue__c=recordId
            );
            versionsToUpdate.add(cv);
            
            ContentDocumentLink cdl = new ContentDocumentLink(
                ContentDocumentId = contentDocId, 
                LinkedEntityId = recordId,
                ShareType = 'V',
                Visibility = 'AllUsers'
            );
            linksToInsert.add(cdl);
            
            if (attachmentType == 'Exterior Front of Location') {
                venue.Image_1__c = contentDocId;
            } else if (attachmentType == 'Approach to the Location') {
                venue.Image_2__c = contentDocId;
            } else if (attachmentType == 'Actual Functioning Execution of the Location') {
                venue.Image_3__c = contentDocId;
            }
        }
        
        if(!versionsToUpdate.isEmpty()){
            update versionsToUpdate; 
        }
        
        if(!linksToInsert.isEmpty()){
            insert linksToInsert;
        }

        venue.Image_Uploaded__c = true;
        //Added As part of NCPSL_24380
      if (venue.venue_open_date__c == null) {
            venue.venue_open_date__c = Date.today();
        }
        update venue; 
    }

    
    private static void deleteContentDocument(String contentDocumentId) {
        if (String.isBlank(contentDocumentId)) {
            return; 
        } 
        try {
            List<ContentDocumentLink> linksToDelete = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE ContentDocumentId = :contentDocumentId
            ];

            if (!linksToDelete.isEmpty()) {
                delete linksToDelete;
            }
        } catch (DmlException e) {
            System.debug('Error deleting ContentDocumentLink records: ' + e.getMessage());
        }

       
        try {
            List<ContentDocument> docsToDelete = [
                SELECT Id
                FROM ContentDocument
                WHERE Id = :contentDocumentId
            ];

            if (!docsToDelete.isEmpty()) {
                delete docsToDelete;
            }
        } catch (DmlException e) {
            System.debug('Could not delete ContentDocument ' + contentDocumentId + ': ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, String> getVenueImageNames(String recordId) {
        Venue__c venue = [
            SELECT Image_1__c, Image_2__c, Image_3__c
            FROM Venue__c WHERE Id = :recordId LIMIT 1
        ];

        Map<String, String> imageNames = new Map<String, String>();
        List<String> docIds = new List<String>();
        if (venue.Image_1__c != null) docIds.add(venue.Image_1__c);
        if (venue.Image_2__c != null) docIds.add(venue.Image_2__c);
        if (venue.Image_3__c != null) docIds.add(venue.Image_3__c);
        system.debug('docIds'+docIds);

        Map<String, ContentVersion> versionMap = new Map<String, ContentVersion>();
        for (ContentVersion cv : [
            SELECT ContentDocumentId, Title
            FROM ContentVersion
            WHERE ContentDocumentId IN :docIds
            ORDER BY CreatedDate DESC
        ]) {
            if (!versionMap.containsKey(cv.ContentDocumentId)) {
                 versionMap.put(cv.ContentDocumentId, cv);
            }
        }

        if (venue.Image_1__c != null && versionMap.containsKey(venue.Image_1__c)) {
            imageNames.put('image1', versionMap.get(venue.Image_1__c).Title);
        }
        if (venue.Image_2__c != null && versionMap.containsKey(venue.Image_2__c)) {
            imageNames.put('image2', versionMap.get(venue.Image_2__c).Title);
        }
        if (venue.Image_3__c != null && versionMap.containsKey(venue.Image_3__c)) {
            imageNames.put('image3', versionMap.get(venue.Image_3__c).Title);
        }
        system.debug('imageNames '+imageNames);
        return imageNames;
    }
}