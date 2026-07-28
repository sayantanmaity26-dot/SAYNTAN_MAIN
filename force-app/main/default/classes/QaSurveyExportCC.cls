/**
 *  Custom controller for QA Survey PDF saving quick action
 *  @name   QaSurveyExportCC
 *  @author Accenture
 */
public without sharing class QaSurveyExportCC {
    public static string QA_SURVEY='QA Survey_';
	@AuraEnabled
    public static String getUrl(){
        String url=URL.getSalesforceBaseUrl().getHost();
       String myDomain = url.split('\\.')[0];
 
        url='https://' + myDomain + '--' + 'c.visualforce.com'+'/apex/PdfGeneratorForQASurvey?Id=';
        return url;
    }
   /* START HELPER METHODS ------------------------------------------------- */

    /**
     *  Helper to generate file from VisualForce page as PDF.
     *  @name       buildFile
     *  @author     ..
     *  @param      vfRef - ID of QA Survey to generate VisualForce PDF
     *  @return     Blob with contents of generated PDF
     *  @since      3.0
     *  @version    3.0
     */
    @testVisible
    private static Blob buildFile(Id vfRef) {
        /* create PageReference with URL parameters to generate PDF */
        PageReference pdf = Page.PdfGeneratorForQASurvey;
        pdf.getParameters().put( 'Id', vfRef );

        /* build in a try-catch block to aid in testing */
        try {
            return pdf.getContent(); 
        } catch (Exception e) {
            return Blob.valueOf('Error: page not found.');
        }
    }


    /**
     *  Helper to build file attachment ContentDocumentLink.
     *  @name       buildFileAttachment
     *  @author     ..
     *  @param      file - newly created ContentVersion record
     *  @param      parent - ID of QA Survey to attach file to
     *  @return     String with error from file attachment creation if failed, null otherwise
     *  @since      3.0
     *  @version    3.0
     */
    private static String buildFileAttachment(ContentVersion file, Id parent) {
        List<ContentVersion> newCv = [ SELECT Id, ContentDocumentId
                                         FROM ContentVersion
                                        WHERE Id = :file.Id ];
        if ( (newCv != null) && !newCv.isEmpty() ) {
            Database.SaveResult cdlResult = Database.insert( new ContentDocumentLink(
                ContentDocumentId = newCv[0].ContentDocumentId,
                LinkedEntityId = parent
            ) );
            if ( cdlResult.isSuccess() ) {
                return null;
            }
            return 'Created a new File but could not attach it to the QA Survey';
        }
        return 'Could not find new File to build attachment';
    }


    /**
     *  Helper to generate file name by comparing Account name length to max allowed.
     *  @name       buildFileName
     *  @author     ..
     *  @param      acctName - Account name from QA Survey
     *  @param      prevCount - count of previously related ContentDocument records
     *  @return     String with file name based on related account and previous version count
     *  @since      2.1
     *  @version    3.0
     */
    private static String buildFileName(String acctName, Integer prevCount) {
        Integer maxAcctNameLen = Integer.valueOf(System.Label.Account_Name_Length_for_QA_Survery_Files);
        return 'QA Survey_' + ( ( maxAcctNameLen >= acctName.length() ) ?
                acctName : acctName.substring(0, maxAcctNameLen) ) + '_V' + prevCount;
    }


    /**
     *  Helper to determine file update or not by checking the time of the most recent file.
     *  @name       buildFileUpdate
     *  @author     ..
     *  @param      cdls - List of related ContentDocumentLinks
     *  @return     ID with most recent ContentDocument if created in the past hour, null otherwise
     *  @since      3.0
     *  @version    3.0
     */
    private static Id buildFileUpdate(List<ContentDocumentLink> cdls) {
        if ( (cdls != null) && !cdls.isEmpty() ) {
            return ( (cdls[0].ContentDocument.CreatedDate > System.now().addHours(-1)) && cdls[0].ContentDocument.Title.startsWith(QA_SURVEY)) ?
                    cdls[0].ContentDocumentId : null;
        }
        return null;
    }
    Public static Integer countFiles(Id parentId){
        List<ContentDocumentLink> cdocLink=[Select ContentDocumentId,LinkedEntityId,ContentDocument.Title From ContentDocumentLink
                                            WHERE LinkedEntityId=:parentId and ContentDocument.Title LIKE 'QA Survey_%'];
        Integer Count=0;
        for(ContentDocumentLink cdl:cdocLink){
            String titleDoc=String.valueof(cdl.ContentDocument.Title);
            if(titleDoc.startsWith(QA_SURVEY)){
                count=count+1;
            }
        }
        return count;
    }

    /* END HELPER METHODS --------------------------------------------------- */

    /**
     *  Handles creating and attaching the PDF export to the parent record.
     *  @name       createPdf
     *  @author     ..
     *  @param      surveyId - QA Survey for file creation and attachment
     *  @return     String with error if the file was not created, null otherwise
     *  @since      2.1
     *  @version    3.0
     */
    @AuraEnabled
    public static String createPdf(String surveyId) {
        Id survey = Id.valueOf( String.escapeSingleQuotes(surveyId) );
        if ( Schema.QA_Survey__c.SObjectType == survey.getSobjectType() ) {
            /* query for Account name as well as related ContentDocuments to get version */
            List<QA_Survey__c> parent = [ SELECT Id, Account_Name__r.Name,
                                                 (Select ContentDocumentId, ContentDocument.CreatedDate,ContentDocument.Title From ContentDocumentLinks  where ContentDocument.Title LIKE 'QA Survey_%' Order by ContentDocument.CreatedDate desc limit 1)
                                            FROM QA_Survey__c
                                           WHERE Id = :survey ];
            if ( (parent != null) && !parent.isEmpty() ) {
                Blob file = buildFile(parent[0].Id);
                Id fileUpdate = buildFileUpdate(parent[0].ContentDocumentLinks);
                Integer countOfPreviousVersions=countFiles(survey);
                String fileName = buildFileName( parent[0].Account_Name__r.Name.trim(),
                        ( countOfPreviousVersions + ( (fileUpdate == null) ? 1 : 0 ) ) );

                ContentVersion newFile = new ContentVersion(
                    ContentDocumentId   = fileUpdate,
                    PathOnClient        = fileName + '.pdf',
                    Title               = fileName,
                    VersionData         = file
                );
                Database.SaveResult cvResult = Database.insert(newFile);
                if ( cvResult.isSuccess() ) {
                    if ( fileUpdate == null ) {
                        return buildFileAttachment( newFile, parent[0].Id );
                    }
                    return null;
                }
                return 'Failed to create file';
            }
            return 'Could not find a QA Survey with the passed ID';
        }
        return 'Passed ID is not for a QA Survey record';
    }
}