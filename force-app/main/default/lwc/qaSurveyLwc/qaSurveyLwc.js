'use strict';
/* eslint-disable no-console */
import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getSections from '@salesforce/apex/QaSurveyCC.getSections';
import saveFilesInfo from '@salesforce/apex/QaSurveyCC.saveFilesInfo';
import getResults from '@salesforce/apex/QaSurveyCC.getResults';
import venueSave from '@salesforce/apex/QaSurveyCC.venueSave';
import questionLabel from '@salesforce/apex/QaSurveyCC.questionLabel';
/* QA Survey-related object/fields */
import QA_SURVEY_OBJECT from '@salesforce/schema/QA_Survey__c';
import QA_SURVEY_ACCOUNT_NAME_FIELD from '@salesforce/schema/QA_Survey__c.Account_Name__c';
import QA_SURVEY_VENUE_FIELD from '@salesforce/schema/QA_Survey__c.Venue__c';
import QA_SURVEY_VISIT_DATE_FIELD from '@salesforce/schema/QA_Survey__c.Date_of_Visit__c';
import { ExtraTypeInfo } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import Id from '@salesforce/user/Id';
export default class QaSurveyLwc extends NavigationMixin(LightningElement) {
    /* QA Survey-relaed object/field details */
    @track  qaAccountName       = QA_SURVEY_ACCOUNT_NAME_FIELD.fieldApiName;
    @track  qaApi               = QA_SURVEY_OBJECT.objectApiName;
    @track  qaVenue             = QA_SURVEY_VENUE_FIELD.fieldApiName;
    @api  qaVisitDate         = QA_SURVEY_VISIT_DATE_FIELD.fieldApiName;
    @track isOpenModal = true;
    @api    acctId;
    primaryAccId;
    @api userId = Id;
    /*---Updated as a part of NCPSL-24252---*/
    @track  activeSections      = ['QA_Visit_Information','Brand_Marketing','Menu_Board','Beverage_Ingredients','Beverage_Quality','Beverage_Preparation','Coffee_Freshness','Branded_Paper','Water_Filters','Trade_Asset','Site_Condition','Location_Photos','Comments'];
    @track  general;
    @track  loaded              = false;
    @track  sections;
    @track  showAddInfoModal    = false;
    @track  curQuestion;
    @track filesByQuestion = {}; // Added as per NCPSL-24401
    @track curDocId;
    @track qaSurveyImageInfo = { id:'', title: '', description: '', question: '' };
    @api recordId;
    @api qaSurveyImgInfo;
    @api strSuccessMessage;
    @api curtarget;
    @api strSuccessFlag;
    files                       = [];
    stagedFiles                 = [];
    qaSurveyImageArray          = [];
    @track strQaSurveyImageArray;
    error = '';
    @api objectNameNew='Venue__c';
    @api fieldNameNew='Name';
    @api objectApiName = 'QA_Survey__c';
    //@api txtclassname;
    @api searchRecords=[];
    @api LoadingText=false;
    @api selectRecordId = '';
    @api selectRecordName;
    @api Label='Venue';
    @api required = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @track iconFlag =  true;
    @track clearIconFlag = false;
    @track uploadedFileName;   // Added as part of NCPSL-24401
    @track inputReadOnly = false;
    @api repAccounts;
    @api repAccId;
    @api value= '';
    @api lookupFieldApi = 'Venue__c';
    @api currentText;
    @api venueField;
    @api fName;
    @api iconDisplay=false;
    @api visitDate;
    @track label;//Updated to  track
    /*---Adding this as part of NCPSL-23993---*/
    isPhotoRequired= false;
    isSubQuestion=false;

 /*   @wire(getObjectInfo, { objectApiName: QA_Survey__c })
    objectInfo;
    get recordTypeId() {

        const rtis = this.objectInfo.data.recordTypeInfos;

        return Object.keys(rtis).find(rti => rtis[rti].name === 'NCP QA Survey Rec');
    }
*/
    connectedCallback() {
        this.primaryAccId = this.acctId;
        getSections( {acctId:this.acctId} )
            .then( ret => {
                if ( ret != null ) {
                    this.sections = ret;
                    /*---Adding this as part of NCPSL-23993---*/
                    //Commenting below line as part of NCPSL-24252
                   // const instruction = ' - Note: If answer is "NO" for main questions, identify which of the follow up questions best describes the issue or observation at this location?\n Answer Yes or No and provide supporting photos for all non-compliant items.';//Added new
                    //Added as part of NCPSL-19457
                    this.sections.forEach(section => {
                        /*---Added as a part of NCPSL-24252---*/
                        section.showNoteAfter = (section.api === 'QA_Visit_Information');                      
                     //Adding below line as part of NCPSL-24498                     
                        section.showNoteBefore = (section.api === 'QA_Visit_Information');
                        if(section.api === 'QA_Visit_Information'){
                            section.fields.forEach(field =>{
                                if(field.accountflag){
                                
                                    this.primaryAccId = field.value;
                                    this.acctId = field.value;
                                }
                            });
                        }
                         /*Added as a part of NCPSL-22838*/
                        /*---Updated as a part of NCPSL-24252---*/
                        if(section.api ==='Brand_Marketing' || section.api ==='Menu_Board' || section.api ==='Beverage_Ingredients' || 
                            section.api ==='Beverage_Quality' || section.api ==='Beverage_Preparation' || section.api ==='Coffee_Freshness' || 
                            section.api ==='Branded_Paper' || section.api ==='Water_Filters' || section.api ==='Trade_Asset' || 
                            section.api ==='Site_Condition' || section.api ==='Location_Photos' || section.api ==='Comments'){
                            let showEquipment = false;
                            /*---Adding this as part of NCPSL-23993---*/
                            //Commenting below line as part of NCPSL-24252
                           // section.label = 'Survey Questions' + instruction;
                            section.fields.forEach(f => {
                                f.isSubQuestion=false;
                                if (f.api === 'Equipment_Type__c'
                                ||f.api === 'Mkgt_materials_are_not_current_approved__c'
                                ||f.api === 'Required_WPS_not_to_display_standards__c'
                                ||f.api === 'Wrong_seasonal_promo_displayed__c'
                                ||f.api === 'Unauthorized_use_of_the_SBUX_logo__c'
                                ||f.api === 'SBUX_merch_or_bev_products_are_sold__c'
                                ||f.api === 'SBUX_logo_apron_or_SBUX_green_apron_worn__c'
                                ||f.api === 'Does_not_have_right_brand_representation__c'
                                ||f.api === 'Operator_identity_not_present__c'
                                ||f.api === 'Beverages_not_listed_correctly__c'
                                ||f.api === 'Non_approved_ingredients_are_being_used__c'
                                ||f.api === 'Non_SBUX_coffee_brand_is_being_served__c'
                                ||f.api === 'Beverage_build_is_incorrect__c'
                                ||f.api === 'Beverage_standards_not_being_followed__c'
                                ||f.api === 'All_products_w_in_printed_expire_on_pkg__c'
                                ||f.api === 'Barista_handles_ice_while_making_drinks__c'
                                ||f.api === 'Equipment_and_bar_area_cleaning_is_poor__c'
                                ||f.api === 'Staff_training_materials_are_not_avail__c'
                                ||f.api === 'Frappuccino_unapproved_ice_scoop_used__c'
                                ||f.api === 'Timer_for_fresh_brewed_coffee_are_absent__c'
                                ||f.api === 'Improper_coffee_bag_used_for_brew_volume__c'
                                ||f.api === 'Brewed_drip_coffee_is_out_of_temp_range__c'
                                ||f.api === 'Coffee_Brewer_water_filter_is_expired__c'
                                ||f.api === 'Espresso_machine_water_filter_is_expired__c'
                                ||f.api === 'Branded_paper_not_used_for_cold_drinks__c'
                                ||f.api === 'Branded_paper_is_not_used_for_hot_drinks__c'
                                ||f.api === 'Coffee_Brewer_water_filter_is_missing__c'
                                ||f.api === 'Espresso_machine_water_filter_is_missing__c'
                                ||f.api === 'Location_does_not_meet_WPS_expectations__c'
                                ||f.api === 'Location_photos_not_avail_in_Salesforce__c'
                                ) {
                                    f.hideField = !showEquipment;
                                    f.hideUpload= true; // Hide or show the field
                                    f.isSubQuestion=true;
                                }

                            if(f.api=='Measuring_Beverage_Quality__c')
                            {
                                f.disabled=true;
                            }
                            if (f.api === 'Are_espresso_shots_to_quality__c' 
                            || f.api === 'Tall_Caramel_Macchiato_prep_correct__c'
                            ||f.api === 'Tall_Caffe_Latte_prep_temp_correct__c')  {
                                f.isSubQuestion = true;
                            }
                            }); //End of NCPSL-23993
                        }
                    });  
                  this.sections = [...this.sections]; // Refresh UI
                  // NCPSL-24401: Start
                    if (this.sections) {
                    this.sections.forEach(sec => {
                        (sec.fields || []).forEach(f => {
                    if (f.filesList === undefined)      f.filesList = [];
                    if (f.filesCompleted === undefined) f.filesCompleted = false;
                    if (f.existingLine === undefined)   f.existingLine = '';
                    });
                    });
                    this.sections = [...this.sections];}

                    this.recomputeFilesByQuestion(); // NCPSL-24401: End
                    //End
                } else {
                    //alert('else');
                    this.dispatchEvent( new ShowToastEvent( {
                        title   : 'The QA Survey object is not set up',
                        variant : 'error',
                    } ), );
                    this.dispatchEvent( new CustomEvent('close') );
                }
            } )
            .catch( err => {
                console.error( 'ERROR: qaSurveyLwc.js @ wireSections .. ' +
                        JSON.stringify( err ) );
            } )
            .finally( _ => {
                this.loaded = true;
                this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
                this.template.querySelector("[data-id='form']").classList.remove('slds-hide');
            } );
    }
    //NCPSL-19457: Added getter for fetching accountId and data clear
    @api get accountId(){
        if(this.acctId !== null && this.primaryAccId !== null 
            && this.acctId!== undefined && this.primaryAccId !== undefined){
            if(this.acctId !== this.primaryAccId && this.fName !== null && this.fName !== undefined){
                this.clearValues();
            }
            this.primaryAccId = this.acctId;
            return this.acctId;
        } else if(this.acctId === undefined && this.loaded && this.fName != undefined && this.fName != null){
            this.clearValues();
            return this.acctId;
        } else {
            return this.acctId;
        }
    }
    
    /* handles data from account lookup field, venue and date field */
    /* This method is not required. Will remove after proper test */
    handleInputChange(event){
        this.fName= event.target.fieldName;
        if (this.fName  === 'Account_Name__c') {
            this.acctId = event.target.value;
        }
        if(this.fName==='Date_of_Visit__c'){
            this.visitDate=event.target.value;
        }
     /*Added as a part of NCPSL-22838*/
      const fieldApi = event.target.fieldName;
        const fieldValue = event.target.value;
 
        this.sections.forEach(section => {
            section.fields.forEach(field => {
                if (field.api === fieldApi) {
                    field.value = fieldValue;         
                    // Toggle Equipment_Type__c visibility
                    if (field.api === 'Confirmed_TA_at_location_match_SN_on_Acc__c') {
                        section.fields.forEach(f => {
                            if (f.api === 'Equipment_Type__c') {
                                f.hideField = fieldValue !== 'No';
                            }
                        });
                    }
                     /*---Adding this as part of NCPSL-23993---*/
                    field.isPhotoRequired =
                    //Commenting below line as part of NCPSL-24498
                     /* (field.value === 'No' && field.isSubQuestion === false) || */
                     //Adding below line as part of NCPSL-24498
                        (field.value === 'No' && field.api === 'Confirmed_TA_at_location_match_SN_on_Acc__c') ||
                        (field.value === 'Yes' && field.isSubQuestion === true);           
                    if (field.api === 'NCP_Brand_marketing_current_approved__c') {

                        /*---Adding this as part of NCPSL-23993---*/
                       const isNo = fieldValue === 'No'; 
                        section.fields.forEach(f => {
                            if (f.api === 'Mkgt_materials_are_not_current_approved__c' 
                            || f.api === 'Required_WPS_not_to_display_standards__c'
                            ||f.api === 'Wrong_seasonal_promo_displayed__c'
                            ||f.api === 'Unauthorized_use_of_the_SBUX_logo__c'
                            ||f.api === 'SBUX_merch_or_bev_products_are_sold__c'
                            ||f.api === 'SBUX_logo_apron_or_SBUX_green_apron_worn__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'NCP_Menu_board_is_properly_branded__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Does_not_have_right_brand_representation__c' 
                            || f.api === 'Operator_identity_not_present__c'
                            ||f.api === 'Beverages_not_listed_correctly__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'Only_approved_beverage_ingredients_used__c') {
                        /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Non_approved_ingredients_are_being_used__c' 
                                || f.api === 'Non_SBUX_coffee_brand_is_being_served__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'NCP_Beverage_prep_instructions_followed__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Beverage_build_is_incorrect__c' 
                            || f.api === 'Beverage_standards_not_being_followed__c'
                            ||f.api === 'All_products_w_in_printed_expire_on_pkg__c'
                            ||f.api === 'Barista_handles_ice_while_making_drinks__c'
                            ||f.api === 'Equipment_and_bar_area_cleaning_is_poor__c'
                            ||f.api === 'Staff_training_materials_are_not_avail__c'
                            ||f.api === 'Frappuccino_unapproved_ice_scoop_used__c'
                            ) {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'Coffee_is_fresh_timers_are_being_used__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Timer_for_fresh_brewed_coffee_are_absent__c' 
                            || f.api === 'Improper_coffee_bag_used_for_brew_volume__c'
                            ||f.api === 'Brewed_drip_coffee_is_out_of_temp_range__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'Branded_paper_is_used__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Branded_paper_not_used_for_cold_drinks__c' 
                            || f.api === 'Branded_paper_is_not_used_for_hot_drinks__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'NCP_Water_filters_installed_within_date__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Coffee_Brewer_water_filter_is_expired__c' 
                            || f.api === 'Espresso_machine_water_filter_is_expired__c'
                            ||f.api === 'Coffee_Brewer_water_filter_is_missing__c'
                            ||f.api === 'Espresso_machine_water_filter_is_missing__c')  {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'Location_clean_presentable_for_WPS__c') {
                         /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Location_does_not_meet_WPS_expectations__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                    if (field.api === 'Are_Three_Location_Photos_in_Salesforce__c') {
                        /*---Adding this as part of NCPSL-23993---*/
                        const isNo = fieldValue === 'No';
                        section.fields.forEach(f => {
                            if (f.api === 'Location_photos_not_avail_in_Salesforce__c') {
                                f.hideField = fieldValue !== 'No';
                                f.hideUpload = fieldValue !=='No';
                            }
                        });
                    }
                }
            });
        });
 
        this.sections = [...this.sections]; // Refresh UI
        this.recomputeFilesByQuestion(); // NCPSL-24401
    
    }
    searchField(event) {
        var currentText = event.target.value;
        this.LoadingText = true;

        getResults({ ObjectName: this.objectNameNew, fieldName: this.fieldNameNew, value: currentText,accId:this.acctId ,editAccId:null})
        .then(result => {
            this.searchRecords= result;
            this.LoadingText = false;

            this.txtclassname =  result.length > 0 ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open' : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
            if(currentText.length > 0 && result.length === 0) {
                this.messageFlag = true;
            }
            else {
                this.messageFlag = false;
            }

            if(this.selectRecordId != null && this.selectRecordId.length > 0) {
                this.iconFlag = false;
                this.clearIconFlag = true;
            }
            else {
                this.iconFlag = true;
                this.clearIconFlag = false;
            }
        })
        .catch(error => {
            console.log('-------error-------------'+error);
            console.log(error);
        });

    }

   setSelectedRecord(event) {
        this.currentText = event.currentTarget.dataset.id;
        this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        this.iconFlag = false;
        this.clearIconFlag = true;
        this.selectRecordName = event.currentTarget.dataset.name;
        var selectName = event.currentTarget.dataset.name;
        this.selectRecordId = this.currentText;
        this.inputReadOnly = true;
        const selectedEvent = new CustomEvent('selected', { detail: {selectName}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }

    resetData() {
        this.selectRecordName = '';
        this.selectRecordId = '';
        this.inputReadOnly = false;
        this.iconFlag = true;
        this.clearIconFlag = false;
        this.messageFlag = false;//Added as part of NCPSL-19457
        this.connectedCallback();
    }
    /* handles the form submission when saved at last. and also error handling */
    
    handleError(event) {
        event.preventDefault();
        let i=0;
        let j=0;
        const allFields=[];
         /*---Adding this as part of NCPSL-23993---*/
        let missingRequiredUploads = false;
        //NCPSL-19246   
        this.template.querySelector("[data-id='spinner']").classList.remove('slds-hide');
            const inputFields = this.template.querySelectorAll(
                'lightning-input-field'
            ); 
            this.venueField = this.template.querySelector('lightning-input[data-my-id=in3]').value;
            if (inputFields) {
                inputFields.forEach(field => {
                    if(field.required===true){
                        j=j+1;
                        if(field.value === '' || field.value===null){
                            allFields.push(field.value);
                        }else{
                            i=i+1;
                        }
                    }
                });
            }
           /*---Adding this as part of NCPSL-23993---*/
           this.sections.forEach(section => {
            section.fields.forEach(field => {
                if (field.isPhotoRequired === true && field.hideUpload === false) { 
                    j = j + 1;
                    
                    // Check if a file has been uploaded for this specific question API
                    const isFileUploaded = this.qaSurveyImageArray.some(
                        img => img.question === field.api
                    );

                    if (!isFileUploaded) {
                        // If required but no file uploaded
                    
                        missingRequiredUploads = true;
                    } else {
                        i = i + 1;
                    }
                }
            });
        });
            

            if(this.qaAccountName==='' || this.acctId===null || this.acctId===''){
                j=j+1;
                allFields.push(this.qaAccountName);
            }
            if(this.visitDate==='' || this.visitDate===undefined||this.visitDate===null){
                j=j+1;
                allFields.push(this.visitDate);
            }
            
            /*---Adding this as part of NCPSL-23993---*/
            if(missingRequiredUploads){
            
                this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
                const evt = new ShowToastEvent({
                    title:  '',
                    message: 'Please upload supporting photos for non-compliant items.',
                    variant: 'error'
                });
                this.dispatchEvent(evt);
                
               }
            if((allFields.length>0||this.venueField==='')){
            //NCPSL-19246
            this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
            const evt = new ShowToastEvent({
                title:  '',
                message: 'Please fill all the Mandatory fields',
                variant: 'error'
            });
            this.dispatchEvent(evt);
           } 
           /*Start of NCPSL-19361*/
           else if (this.messageFlag || this.currentText == undefined || this.currentText == null || (this.selectRecordName !== this.venueField)){
            this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');

            const evt = new ShowToastEvent({
                title:  '',
                message: 'Please Select a Valid Venue for Account',
                variant: 'error'
            });
            this.dispatchEvent(evt);
           }
           /*End of NCPSL-19361*/
        else if(allFields.length===0 && this.visitDate!=='' && this.selectRecordName === this.venueField && (!this.messageFlag && this.currentText != undefined && this.currentText != null)&&missingRequiredUploads===false) //added missingRequiredUploads===false as part of 23993
            {            
            this.template.querySelector("[data-id='form']").classList.add('slds-hide');
            this.template.querySelector('lightning-record-edit-form').submit();
        }     
    }

    clearValues() {
    
        //Fetch all the QA Survey Input Fields
         const inputFields1 = this.template.querySelectorAll(
                'lightning-input-field'
            );
        //Reset Venue Lookup Field
        this.template.querySelector('lightning-input[data-my-id=in3]').value='';
        this.resetData();
        // Reset Sections
        /*---Updated as a part of NCPSL-24252---*/
        this.activeSections  = ['QA_Visit_Information','Brand_Marketing','Menu_Board','Beverage_Ingredients','Beverage_Quality','Beverage_Preparation','Coffee_Freshness','Branded_Paper','Water_Filters','Trade_Asset','Site_Condition','Location_Photos','Comments'];

        //Added for NCPSL-19457
        this.strQaSurveyImageArray = [];
        this.qaSurveyImageArray = [];
        
        // NCPSL-24401: Start
        this.filesByQuestion = {};
        if (this.sections) {
            this.sections.forEach(sec => {
            (sec.fields || []).forEach(f => {
            f.filesList = [];
            f.filesCompleted = false;
            f.existingLine = '';
            });
        });
        this.sections = [...this.sections];
        } // NCPSL-24401: End
        //Reset all the Input Fields
        if (inputFields1)
        {
            inputFields1.forEach(Ifield => {
                let fName= Ifield.id;
                let accountId = this.accId;
                if( fName.startsWith('Account_Name'))
                {
                    if(accountId ===undefined){
                        Ifield.value = '';
                    }else{
                        Ifield.value = accountId;
                    }
                }//Changed else condition to else If as part of NCPSL-19457
                else if(Ifield.value !== null){
                    Ifield.reset();
                }
            });
        }
        this.fName = null;
    }
    /** This method is called after successful save of qAsurvey record */
    handleSave(evt) {
        this.recordId=evt.detail.id;
       /* stores info added to photos to be added after survey is complete */
       //saveFilesInfo({ idParent: this.recordId, strQaSurveyImageArray: JSON.stringify(this.qaSurveyImageArray), newFlag:'true'}).then({
       // NCPSL-24401: pass a real boolean so create flow inserts CDL properly
        saveFilesInfo({
        idParent: this.recordId,
        strQaSurveyImageArray: JSON.stringify(this.qaSurveyImageArray),
        newFlag: true
        }).then({
        }).catch(error => {
               this.error = error;
               console.log('error while save img: '+console.log(this.error));
       });
       venueSave({ qaId: this.recordId, venueId:this.currentText}).then(_ =>{
       }).catch(error => {
            this.error = error;
            console.log('error while saving venue: '+console.log(this.error));
      }).finally( _ => {
          console.log('closing/.....................');
        //this.template.querySelector('form').reset();
        this.clearValues();

    } );

    const evtNav = new ShowToastEvent({
        title: 'QA Survey is created',
        message: 'success',
        variant: 'success'
    });

    this.dispatchEvent(evtNav);
    setTimeout(function(){ console.log('delay ...'); }, 3000);

      this[NavigationMixin.Navigate]({
          type: 'standard__recordPage',
          attributes: {
              'recordId': evt.detail.id,
              'objectApiName': 'QA_Survey__c',
              'actionName': 'view',
          },
      });
      this.dispatchEvent( new CustomEvent('refresh') );

    }


    /* shows a modal to include title, description, and question API to photo */
    handleFileUpload(evt) {
        evt.detail.files.forEach( f => {
            this.curDocId=f.documentId;           
            this.uploadedFileName = f.name; // Added as per NCPSL-24401
            this.strSuccessFlag=true;
            this.strSuccessMessage='File Uploaded Successfully';
            this.stagedFiles.push(f.documentId);
        } );
        //Commented the below line as it is not showing the imageTitle if we are uploading images multiple times

        //this.showAddInfoModal = ( this.stagedFiles.length > 0 );
        this.curQuestion=evt.target.dataset.question;
        questionLabel({fieldApi:this.curQuestion}).then(result =>{
            this.label=result;
            //Added the below code for showing the imageTitle if we are uploading images multiple times

             setTimeout(() => {
        const input = this.template.querySelector("[data-id='imageTitle']");
        if (input) {
            input.value = this.label;
        }
    }, 0);
            this.showAddInfoModal = ( this.stagedFiles.length > 0 );
         }).catch(error => {
              this.error = error;
              console.log('error while saving venue: '+console.log(this.error));
        });
        this.template.querySelector("[data-id='addInfoModal']").classList = '';

    }

 

    saveAddedInfo(evt) {
        evt.preventDefault();
        this.qaSurveyImageInfo={ id:'', title: '', description: '', question: '' };
        let imageTitle=this.template.querySelector('[data-id="imageTitle"]');
        let imageDesc=this.template.querySelector('[data-id="imageDesc"]');
        if(imageTitle.value==='' || imageDesc.value==='' || imageDesc.value===undefined){
            const evt = new ShowToastEvent({
                title:  '',
                message: 'Please fill all the Mandatory fields',
                variant: 'error'
            });
            this.dispatchEvent(evt);
        }else{
        /*this.qaSurveyImageInfo.id = this.curDocId;
        this.qaSurveyImageInfo.title = imageTitle.value;
        this.qaSurveyImageInfo.description = imageDesc.value;
        this.qaSurveyImageInfo.question = this.curQuestion; commented as per NCPSL-24401 */ 
        this.qaSurveyImageInfo = {
            id: this.curDocId,        
            title: imageTitle.value,        
            description: imageDesc.value,
            question: this.curQuestion,        
            displayName: this.uploadedFileName
        };
        // ========== NCPSL-24401  START ==========
        this.qaSurveyImageArray.push(this.qaSurveyImageInfo);
        // ========== NCPSL-24401 FIX END ==========
        // reset the below 3 values
        this.qaSurveyImageInfo={ id:'', title: '', description: '', question: '' };
        this.template.querySelector('[data-id="imageTitle"]').value = '';
        this.template.querySelector('[data-id="imageDesc"]').value='';
        this.template.querySelector("[data-id='addInfoModal']").classList = 'slds-hide';
        // NCPSL-24401: refresh per-question names + Completed/Missing
        this.recomputeFilesByQuestion();
        const evtNav = new ShowToastEvent({
            title: 'Document uploaded Successfully',
            message: 'success',
            variant: 'success'
        });
        this.dispatchEvent(evtNav);
        }
    }
    closePopUp() {
        this.template.querySelector("[data-id='addInfoModal']").classList = 'slds-hide';
    }
    /* handles opening/closing a section to track applicable value */
    handleSectionToggle() {
        // ..
    }

    handleCancel() {
        this.clearValues(); //Added as part of NCPSL-19457
        this.isOpenModal = false;
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'QA_Survey__c',
                actionName: 'home',
            },
        });
     }
    getacceptedFormats() {
        return ['.png','.jpg','.jpeg','TIFF','heif','heic'];
    }
    // NCPSL-24401 Start
    // Build a per-question list of titles with counts from the in-session qaSurveyImageArray
    recomputeFilesByQuestion() {
        const grouped = {};
    
        (this.qaSurveyImageArray || []).forEach(img => {
            if (!img.question) return;
    
            if (!grouped[img.question]) grouped[img.question] = [];
    
            grouped[img.question].push({
                title: img.displayName   
            });
        });
    
        this.filesByQuestion = grouped;
        this.syncFilesToSections();
    }

    syncFilesToSections() { 
    if (!this.sections) return;
    this.sections.forEach(section => {
        (section.fields || []).forEach(field => {
            const list = this.filesByQuestion[field.api] || [];
            field.filesList = list;

                field.filesCompleted = list.length > 0;

                const isCreate = !this.recordId;  // CREATE mode if no recordId

                field.existingLine = list.length
                ? list.map(x =>
                isCreate
                ? x.title   // CREATE → show only title
                : `${x.title}${x.count ? ` (${x.count})` : ''}`  // EDIT → show count
                ).join(', ')
                : '';
                });
                
    });
    this.sections = [...this.sections]; 
    } // NCPSL-24401:End
}