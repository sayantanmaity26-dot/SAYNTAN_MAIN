/** Controller for PdfGeneratorForQASurvey VF page to export QA Survey and images in PDF.
 *  @name       ExportPdfQASurvey
 *  @author     Accenture
 *  @since      1.0
 *  @version    2.1.01
 */
public without sharing class ExportPdfQASurvey {

    public QA_Survey__c qa                      { get;  set; }
    public List<SectionWrapper> sections        { get;  set; }

    /* START HELPER CLASSES ------------------------------------------------- */

    /** Wrapper class to hold all field information
     *  @name   FieldWrapper
     */
    public class FieldWrapper {
        public String apiImage                  { get;  set; }
        public String apiQuestion               { get;  set; }

        /** Default constructor
         *  @name   FieldWrapper
         *  @param  apiImage        String of API name for image field
         *  @param  apiQuestion     String of API name for question field
         */
        public FieldWrapper(String apiImage, String apiQuestion) {
            this.apiImage = apiImage;
            this.apiQuestion = apiQuestion;
        }
    }


    /** Wrapper class to hold all section content (i.e., fields, images, etc.)
     *  @name   SectionWrapper
     */
    public class SectionWrapper {
        public String apiApplicable             { get;  set; }
        public String apiComments               { get;  set; }
        public String label                     { get;  set; }
        public List<ContentVersion> images      { get;  set; }
        public List<FieldWrapper> fields        { get;  set; }

        /** Default constructor
         *  @name   SectionWrapper
         *  @param  apiApplicable   String of API name for image field
         *  @param  apiComments     String of API name for question field
         *  @param  label           String of fieldset label
         *  @param  images          List<ImageWrapper> with all images in section
         *  @param  fields          List<FieldWrapper> with all fields in section
         */
        public SectionWrapper(String apiApplicable, String apiComments, String label, List<ContentVersion> images, List<FieldWrapper> fields) {
            this.apiApplicable = apiApplicable;
            this.apiComments = apiComments;
            this.label = label;
            this.fields = fields;
            this.images = images;
        }
    }

    /* END HELPER CLASSES --------------------------------------------------- */


    /** Helper method to query QA Survey mapping metadata and get all field information.
     *  @name       getFields
     *  @param      fsLabel String of desired fieldset label to reference
     *  @return     List<FieldWrapper> with all field information
     *  @since      2.1.01
     *  @version    2.1.01
     */
    @TestVisible
    private List<FieldWrapper> getFields(String fsLabel) {
        List<FieldWrapper> fields = new List<FieldWrapper>();
        /* if the labels of the metadata records or fieldsets are changed, this logic will fail */
        for ( QA_Survey_Map__mdt qasm : [ SELECT DeveloperName, Checkbox_Field_Name__c,
                                                 Question_Field_Name__c
                                            FROM QA_Survey_Map__mdt
                                           WHERE Label = :fsLabel
                                        ORDER BY DeveloperName asc ] ) {
            fields.add( new FieldWrapper(
                qasm.Checkbox_Field_Name__c,
                qasm.Question_Field_Name__c
            ) );
        }
        return fields;
    }


    /** Helper method to divide images across related sections.
     *  @name       getImages
     *  @param      questionSet     Set<String> with API names of questions to find in images
     *  @param      questionToCvMap Map<String, List<ContentVersion>> with images broken down by question
     *  @return     List<ContentVersion> with images related to 'questionSet'
     *  @since      2.1.01
     *  @version    2.1.01
     */
    @TestVisible
    private List<ContentVersion> getImages(List<String> questionSet, Map<String, List<ContentVersion>> questionToCvMap) {
        List<ContentVersion> images = new List<ContentVersion>();
        for ( String question : questionSet ) {
            if ( questionToCvMap.keySet().contains(question) ) {
                images.addAll( questionToCvMap.get(question) );
            }
        }
        return images;
    }


    /**
     *  @name       buildSections
     *  @return     List<SectionWrapper> with all necessary information and records
     *  @since      2.1.01
     *  @version    2.1.01
     */
    @TestVisible
    private List<SectionWrapper> buildSections() {
        /* query all related files and store by question */
        /* -- query ContentDocumentLink to get all ContentDocumentId values */
        Set<Id> cdIdSet = new Set<Id>();
        for ( ContentDocumentLink cdl : [ SELECT ContentDocumentId
                                            FROM ContentDocumentLink
                                           WHERE LinkedEntityId = :this.qa.Id ] ) {
            cdIdSet.add(cdl.ContentDocumentId);
        }
        /* -- query ContentVersion based on found ContentDocument IDs */
        Map<String, List<ContentVersion>> questionToCvMap = new Map<String, List<ContentVersion>>();
        for ( ContentVersion cv : [ SELECT Id, Description, Title, QA_Survey_Question__c
                                      FROM ContentVersion
                                     WHERE ContentDocumentId in :cdIdSet ] ) {
            /* -- store images in map based on question to determine section */
            if ( questionToCvMap.keySet().contains(cv.QA_Survey_Question__c) ) {
                questionToCvMap.get(cv.QA_Survey_Question__c).add(cv);
            } else {
                questionToCvMap.put( cv.QA_Survey_Question__c, new List<ContentVersion>{ cv } );
            }
        }

        /* query custom metadata for fieldset order */
        List<String> fsNames = new List<String>();
        Map<String, String> nameToApplicableMap = new Map<String, String>();
        Map<String, String> nameToCommentMap = new Map<String, String>();
        Map<String, String> nameToLabelMap = new Map<String, String>();
        
        /*added Active__c = true as this change was added as a part for NCPSL-18247 */
        for ( QA_Survey_Setting__mdt qass : [ SELECT DeveloperName, Label, Applicable_Field__c,
                                                     Comments_Field__c, Order__c
                                                FROM QA_Survey_Setting__mdt
                                               WHERE Order__c > 0 and Active__c = true
                                            ORDER BY Order__c ] ) {
            fsNames.add(qass.DeveloperName);
            nameToApplicableMap.put( qass.DeveloperName, qass.Applicable_Field__c );
            nameToCommentMap.put( qass.DeveloperName, qass.Comments_Field__c );
            nameToLabelMap.put( qass.DeveloperName, qass.Label );
        }
        /* -- get fieldsets and build list of all fields and images */
        List<Schema.FieldSet> fsList = Schema.QA_Survey__c.SObjectType.getDescribe().fieldSets.getMap().values();
        SectionWrapper[] sections = new SectionWrapper[ fsNames.size() ];
        String fsName;
        for ( Schema.FieldSet fs : fsList ) {
            fsName = fs.getName();
            if ( fsNames.contains(fsName) ) {
                List<FieldWrapper> fwList = getFields( nameToLabelMap.get(fsName) );
                /* -- store question fields for this section in list to find photos */
                List<String> questionSet = new List<String>();
                for ( FieldWrapper fw : fwList ) {
                    questionSet.add(fw.apiQuestion);
                }

                /* -- build section */
                sections[ fsNames.indexOf(fsName) ] = new SectionWrapper(
                    nameToApplicableMap.get(fsName),
                    nameToCommentMap.get(fsName),
                    nameToLabelMap.get(fsName),
                    getImages(questionSet, questionToCvMap),
                    fwList
                );
            }
           
        }
        return sections;
    }

    /* END HELPER METHODS --------------------------------------------------- */

    /** Default constructor
     *  @name   ExportPdfQASurvey
     *  @param  sc  Standard VisualForce page controller
     */
    public ExportPdfQASurvey(ApexPages.StandardController sc) {
        Id qaId = Id.valueOf( String.escapeSingleQuotes(ApexPages.currentPage().getParameters().get('Id') ) );
        if ( (qaId != null) && ( Schema.QA_Survey__c.SObjectType == qaId.getSobjectType() ) ) {
            /* build dynamic query to retrieve values from all fields (pull Account Name manually) */
            String qaQuery = 'Select ' +
                    String.join( new List<String>( QA_Survey__c.sObjectType.getDescribe().fields.getMap().keySet() ), ', ' ) +
                    ', Account_Name__r.Name From QA_Survey__c Where Id = :qaId';
            List<QA_Survey__c> qaList = Database.query( String.escapeSingleQuotes(qaQuery) );
            if ( (qaList != null) && !qaList.isEmpty() ) {
                this.qa = qaList[0];
                this.sections = buildSections();
            } else {
                System.debug( '--> ERROR in ExportPdfQASurvey.ExportPdfQASurvey() .. ' +
                    'QA Survey for given ID could not be found' );
            }
        } else {
            System.debug( '--> ERROR in ExportPdfQASurvey.ExportPdfQASurvey() .. ' +
                    'ID passed in URL is not a valid QA Survey ID' );
        }
    }

}