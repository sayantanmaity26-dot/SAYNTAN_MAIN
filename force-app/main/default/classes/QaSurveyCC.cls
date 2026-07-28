/**
 *  @name           QaSurveyCC
 *  @author         Accenture
 *  @description    Custom controller for the 'qaSurveyLwc' component used to
 *                    create new QA Surveys with the ability to attach images inline.
 */
public with sharing class QaSurveyCC {

    /* START METHODS -------------------------------------------------------- */

    /**
     *  @name           getSections
     *  @description    Gets all field sets and related fields on the QA Survey object.
     *  @return         List<FsWrapper> with field set names wrapped with list of
     *                    related fields, null if QA Survey object not found
     */
    @AuraEnabled
    public static List<FsWrapper> getSections(Id acctId) {
        List<FsWrapper> fsL=New List<FsWrapper>();
        // ensure that current schema has 'QA Survey' object
        if ( Schema.getGlobalDescribe().keySet().contains('qa_survey__c') ) {
            /* get custom metadata type that handles survey settings */
            List<String> fsNames = new List<String>();
            
            /*added Active__c = true as this change was added as a part for NCPSL-18247 */
            for ( QA_Survey_Setting__mdt qass : [ SELECT DeveloperName, Order__c
                                                    FROM QA_Survey_Setting__mdt
                                                   WHERE Order__c >= 0 and Active__c = true ORDER BY Order__c asc ] ) {

                fsNames.add(qass.DeveloperName);
            }

            List<Schema.FieldSet> fsList = QA_Survey__c.sObjectType.getDescribe().fieldSets.getMap().values();
            FsWrapper[] sections = new FsWrapper[fsList.size()];
            String fsName;
            for ( Schema.FieldSet fs : fsList ) {
                List<FieldWrapper> fields = new List<FieldWrapper>();
                for ( Schema.FieldSetMember fsm : fs.getFields() ) {
                    boolean hideUpload=false;
                    boolean venueflag=false;
                    boolean accountflag=false;//Added as part of NCPSL-19457
                    computeVisibility(fsm, fields, hideUpload, venueflag, accountflag, acctId);
                    
                }
                /* Added if as this is a part of NCPSL-18247 */
                if(fsNames.contains(fs.getName())){
                fsName = fs.getName();
                sections[ fsNames.indexOf(fsName) ] = new FsWrapper( fsName, fs.getLabel(), fields );
            }
            }
            return sections;            
        }
        return fsL;                    // returning null will close out the component
    }
    
    public static void computeVisibility(Schema.FieldSetMember fsm, List<FieldWrapper> fields, boolean hideUpload, boolean venueflag, boolean accountflag, Id acctId){
                    if(fsm.getLabel()=='Comments' || fsm.getLabel().contains('Section Applicable')
                      || fsm.getLabel()=='Account Name' || fsm.getLabel()=='Venue' || fsm.getLabel()=='Visit Date'|| fsm.getLabel()=='Equipment Type' || fsm.getLabel()=='Caffe Latte Comments' || fsm.getLabel()=='Caramel Macchiato Comments'
                      || fsm.getLabel()=='Espresso Shots Comments' || fsm.getLabel()=='4. Measuring Beverage Quality'){//Added Equipment Type as part of NCPSL-22838 & NCPSL-23993
                          hideUpload=true;
                          if(fsm.getLabel()=='Account Name'){
                              accountflag=true;//Aded as part of NCPSL-19457 to show account separately
                              fields.add( new FieldWrapper( ( fsm.getDbRequired() || fsm.getRequired() ),
                                                           fsm.getFieldPath(), fsm.getLabel(), acctId, hideUpload, false,false,accountflag ) );

                          }
                          else if(fsm.getLabel()=='Venue'){
                               venueflag=true;
                               fields.add( new FieldWrapper( ( fsm.getDbRequired() || fsm.getRequired() ),
                                                           fsm.getFieldPath(), fsm.getLabel(), null, hideUpload, false,venueflag,false ) );
                          }
                          else{
                          	fields.add( new FieldWrapper( ( fsm.getDbRequired() || fsm.getRequired() ),
                                                           fsm.getFieldPath(), fsm.getLabel(), null, hideUpload, false,false,false ) );

                          } 
                        }else{
                    	hideUpload=false;

                        fields.add( new FieldWrapper( ( fsm.getDbRequired() || fsm.getRequired() ),
                                                     fsm.getFieldPath(), fsm.getLabel(), null, hideUpload, false,false,false ) );


                    }
        }

     @AuraEnabled
    public static Boolean saveFilesInfo(Id idParent, String strQaSurveyImageArray, Boolean newFlag){
        List<imgWrapper> lstImgInfo = buildResourceObject(strQaSurveyImageArray);
        List<ContentDocumentLink> cdlList=new List<ContentDocumentLink>();
        List<ContentVersion> cvList = new List<ContentVersion>();
        List<Id> docIdList=new List<id>();
        for(imgWrapper imgInfo:lstImgInfo){
            if(imgInfo.id!=null){
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId=idParent;
                cdl.ContentDocumentId=imgInfo.id;
                cdl.Visibility='AllUsers';
                if(cdl.LinkedEntityId!=null && cdl.ContentDocumentId!=null){
                    cdlList.add(cdl);
                }
                docIdList.add(imgInfo.id);
            }
        }
        insertContentDocList(newFlag, cdlList);
        
        List<ContentVersion> cverList=[SELECT Id,Title,FileType,Description,ContentDocumentId,QA_Survey_Question__c from ContentVersion where ContentDocumentId in: docIdList];
        for(ContentVersion cver:cverList){
            for(imgWrapper imgInfo:lstImgInfo){
                if(imgInfo.id!=null && cver.ContentDocumentId==imgInfo.id){
                    cver.Title = imgInfo.title;
                    cver.Description = imgInfo.description;
                    cver.QA_Survey_Question__c = imgInfo.question;
                }
            }
        }

        update cverList;

        // update the checkboxes if the respective questions have images uploaded
       Boolean jobDone =  updateQASurveyCheckboxes(cverList, idParent);
        return  jobDone;

    }

    /* END METHODS ---------------------------------------------------------- */

    /* START HELPER CLASSES ------------------------------------------------- */

    /**
     *  @name           FieldWrapper
     *  @description    Helper class to wrap details about fields.
     */
    public class FieldWrapper {
        @AuraEnabled    public Boolean required;
        @AuraEnabled    public String api;
        @AuraEnabled    public String label;
        @AuraEnabled    public String value;
        @AuraEnabled    public Boolean hideUpload;
        @AuraEnabled	public Boolean uploadflag=false;
        @AuraEnabled    public Boolean venueflag=false;
        @AuraEnabled 	public Boolean accountflag=false;//Added as part of NCPSL-19457

        public FieldWrapper(Boolean required, String api, String label, String value, Boolean hideUpload, Boolean uploadflag,Boolean venueflag, Boolean accountflag) {
            this.required = required;
            this.api = api;
            this.label = label;
            this.value = value;
            this.hideUpload = hideUpload;
            this.uploadflag = uploadflag;
            this.venueflag=venueflag;
            this.accountflag=accountflag;//Added as part of NCPSL-19457
        }
    }


    /**
     *  @name           FsWrapper
     *  @description    Helper class to wrap field set names with list of fields.
     */
    public class FsWrapper {
        @AuraEnabled    public String api;
        @AuraEnabled    public String label;
        @AuraEnabled    public List<FieldWrapper> fields;

        public FsWrapper(String api, String label, List<FieldWrapper> fields) {
            this.api = api;
            this.label = label;
            this.fields = fields;
        }
    }

    /**
     *  @name           imgWrapper
     *  @description    Helper class to wrap image details from lwc.
     */
    public class imgWrapper {
        @AuraEnabled    public String title;
        @AuraEnabled    public String description;
        @AuraEnabled    public String id;
        @AuraEnabled    public String question;

        public imgWrapper(string title, string id, string description, string question) {
            this.title = title;
            this.id = id;
            this.description = description;
            this.question = question;
        }
    }

    public static void insertContentDocList(Boolean newFlag, List<ContentDocumentLink> cdlList){
        system.debug('insert content doc list');
       if(newFlag){
        //for edit the below insert should not happen
            try{
                insert cdlList;
            }catch(Exception e){
                // for edit button the exception is thrown as duplicate value
                system.debug(' exception during Edit ...'+e);
            }
        }
        system.debug('insert content doc list done');
    }


    /* Method used to Parse JSON input from lwc to get the set of image information */
    public static List<imgWrapper> buildResourceObject(string updateStr){
        List<imgWrapper> objList = new List<imgWrapper>();
        JSONParser parser = JSON.createParser(updateStr);
        while (parser.nextToken() != null) {
            if (parser.getCurrentToken() == JSONToken.START_ARRAY) {
                while (parser.nextToken() != null) {
                    if (parser.getCurrentToken() == JSONToken.START_OBJECT) {

                        imgWrapper temp = (imgWrapper)parser.readValueAs(imgWrapper.class);
                        if(temp.question!=null){
                            imgWrapper objVal = new imgWrapper(temp.title,temp.id,temp.description,temp.question);
                            objList.add(objVal);
                        }

                        parser.skipChildren();
                    }
                }
            }
        }
        return objList;
    }
    
    public static Boolean updateQASurveyCheckboxes(List<ContentVersion> cverList, Id idParent) {
        String qaQuery = 'Select ' +
                String.join( new List<String>( QA_Survey__c.sObjectType.getDescribe().fields.getMap().keySet() ), ', ' ) +
                ' From QA_Survey__c Where Id = :idParent';
        List<QA_Survey__c> qaList = Database.query( String.escapeSingleQuotes(qaQuery) );
		/* get custom metadata type that handles survey settings */
        	List<String> questionListInCver = new List<String>();
        	for(ContentVersion cver:cverList){
                questionListInCver.add(cver.QA_Survey_Question__c);
            }

        	for(ContentVersion cver:cverList){
            	for ( QA_Survey_Map__mdt qaMap : [ SELECT Id, DeveloperName, Question_Field_Name__c,
                                                 Checkbox_Field_Name__c FROM QA_Survey_Map__mdt where Question_Field_Name__c in:questionListInCver ] ) {

                           if(cver.QA_Survey_Question__c == qaMap.Question_Field_Name__c ){
                               for(QA_Survey__c qa:qaList){
                                   qa.put(qaMap.Checkbox_Field_Name__c,true);
                               }
                           }

                       }
            }
        boolean retFlag;
        Database.UpsertResult[] ups = Database.Upsert(qaList,false);
        for(Database.UpsertResult u: ups){
            if(u.isSuccess()){
                retFlag = true;
            }else{
                retFlag = false;
            }
        }
        return retFlag;
    }
    /* END HELPER CLASSES --------------------------------------------------- */
    @AuraEnabled
    public static List<SObJectResult> getResults(String ObjectName, String fieldName, String value,Id accId,Id editAccId) {
        string fieldvalueNew;
        Id accountId;
        if(editAccId==null){
        List<Account> accList=[Select Id,Name from Account where Id=:accId];
        fieldvalueNew =accList[0].Name;
        }
        if(editAccId!=null){
        List<QA_Survey__c> qaLi=[Select Id,Account_Name__c from QA_Survey__c where Id=:editAccId];
        accountId=qaLi[0].Account_Name__c;
        List<Account> accListnew=[Select Id,Name from Account where Id=:accountId];
        fieldvalueNew =accListnew[0].Name;
        }
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        if(String.isBlank(value) ){
         if(editAccId==null){
         for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+' FROM '+ObjectName+' WHERE Inactive__c=false AND Account__c=:accId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }
         }
         if(editAccId!=null){
         for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+' FROM '+ObjectName+' WHERE Inactive__c=false AND Account__c=:accountId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }
         }
        }
        else if(String.isNotEmpty(value)){
            sObjectResultList = processNonEmptyValue(editAccId, fieldName, ObjectName, value, accId, sObjectResultList, fieldvalueNew);
           
        }
        
        return sObjectResultList;
    }
    
    public static List<SObJectResult> processNonEmptyValue(Id editAccId, String fieldName, String ObjectName, String value, Id accId,  List<SObJectResult> sObjectResultList, String fieldvalueNew){
           if(editAccId==null){
            for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+' FROM '+ObjectName+' WHERE Inactive__c=false '+'and '+'Name'+' LIKE \'%' + value + '%\'' +' and Account__c=:accId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }
           }
            if(editAccId!=null){
                List<QA_Survey__c> qaLi=[Select Id,Account_Name__c from QA_Survey__c where Id=:editAccId];
        		Id accountId=qaLi[0].Account_Name__c;
            for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+' FROM '+ObjectName+' WHERE Inactive__c=false '+'and '+'Name'+' LIKE \'%' + value + '%\'' +' and Account__c=:accountId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }
           }
        return sObjectResultList;
        }


    public class SObJectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public String recTemp;
        @AuraEnabled
        public Id recIdTemp;
        public SObJectResult(String recNameTemp, string recTempName,Id recvId) {
            recName = recNameTemp;
            recTemp = recTempName;
            recIdTemp=recvId;
        }
    }
    @AuraEnabled
    public static Boolean venueSave(Id qaId, Id venueId) {
        Boolean retFlag = false;
        if(venueId!=null){
            List  <QA_Survey__c> qaWithVenue=[select Id,Venue__c,Name from QA_Survey__c where Id=:qaId];
            qaWithVenue[0].Venue__c=venueId;
            Database.UpsertResult[] ups= Database.upsert(qaWithVenue, false);
            //check for the Success
            for(Database.UpsertResult res : ups)
            {
                if(res.isSuccess()){
                    retFlag = true;
                }
            }

        }
        return retFlag;
    }
    @AuraEnabled
    public static string questionLabel(string fieldApi) {
        String qLabel;
        if(fieldApi!=null){
            Map<String, String> mapLabel = new Map<String, String>();
            for(SObjectField field: SobjectType.QA_Survey__c.fields.getMap().values()) {
                DescribeFieldResult des = field.getDescribe();
                mapLabel.put(des.getName(), des.getLabel());
                if(mapLabel.containsKey(fieldApi)){
                    qLabel= mapLabel.get(fieldApi);
                }
            }
        }
        return qLabel;
    }
         // NCPSL-24736 start
    @AuraEnabled
    public static List<imgWrapper> getExistingFiles(Id qaId) {
        //System.debug('###in apex class');

      List<imgWrapper> results = new List<imgWrapper>();
    //System.debug('qaId => ' + qaId);
    Set<Id> docIds = new Set<Id>();
     List<ContentDocumentLink> links = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :qaId];
    for(ContentDocumentLink cdl : links) {
    docIds.add(cdl.ContentDocumentId);
    }

    for (ContentVersion cv : [
    SELECT Id, Title, ContentDocumentId, Description, QA_Survey_Question__c
    FROM ContentVersion 
    WHERE ContentDocumentId IN :docIds // Use the Set of IDs here
    AND IsLatest = true
    ORDER BY CreatedDate DESC
    ]){
        
        results.add(
            new imgWrapper(
                cv.Title,
                cv.ContentDocumentId,
                cv.Description,
                cv.QA_Survey_Question__c
            )
        );
    }

    return results;
    } // NCPSL-24736 End
}