'use strict';
/* eslint-disable no-console */
import { LightningElement, api, track, wire } from 'lwc';
import { getFieldValue } from 'lightning/uiRecordApi';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getSections from '@salesforce/apex/QaSurveyCC.getSections';
import saveFilesInfo from '@salesforce/apex/QaSurveyCC.saveFilesInfo';
import getResults from '@salesforce/apex/QaSurveyCC.getResults';
import getExistingFiles from '@salesforce/apex/QaSurveyCC.getExistingFiles'; // NCPSL-24736
import venueSave from '@salesforce/apex/QaSurveyCC.venueSave';
import questionLabel from '@salesforce/apex/QaSurveyCC.questionLabel';
/* QA Survey-related object/fields */
import QA_SURVEY_OBJECT from '@salesforce/schema/QA_Survey__c';
import VENUE_OBJECT from '@salesforce/schema/Venue__c';
import QA_SURVEY_ACCOUNT_NAME_FIELD from '@salesforce/schema/QA_Survey__c.Account_Name__c';
import QA_SURVEY_VENUE_FIELD from '@salesforce/schema/QA_Survey__c.Venue__c';
import VENUE_FIELD from '@salesforce/schema/QA_Survey__c.Venue_Name__c';
import QA_SURVEY_VISIT_DATE_FIELD from '@salesforce/schema/QA_Survey__c.Date_of_Visit__c';
import QA_SURVEY_CONFIRMED_TA from '@salesforce/schema/QA_Survey__c.Confirmed_TA_at_location_match_SN_on_Acc__c'; /*Added as a part of NCPSL-22838*/
/*Added as a part of NCPSL-23993*/
import QA_SURVEY_BRANDED_PAPER from '@salesforce/schema/QA_Survey__c.Branded_paper_is_used__c';
import QA_SURVEY_BRAND_MARKETING_CURRENT_AND_APPROVED from '@salesforce/schema/QA_Survey__c.NCP_Brand_marketing_current_approved__c';
import QA_SURVEY_MENU_BOARD_IS_PROPERLY_BRANDED from '@salesforce/schema/QA_Survey__c.NCP_Menu_board_is_properly_branded__c';
import QA_SURVEY_ONLY_APPROVED_BEVERAGE_INGREDIENTS_USED from '@salesforce/schema/QA_Survey__c.Only_approved_beverage_ingredients_used__c';
import QA_SURVEY_BEVERAGE_PREP_INSTRUCTIONS_FOLLOWED from '@salesforce/schema/QA_Survey__c.NCP_Beverage_prep_instructions_followed__c';
import QA_SURVEY_COFFEE_IS_FRESH_AND_TIMERS_ARE_BEING_USED from '@salesforce/schema/QA_Survey__c.Coffee_is_fresh_timers_are_being_used__c';
import QA_SURVEY_WATER_FILTERS_INSTALLED_AND_WITHIN_DATE from '@salesforce/schema/QA_Survey__c.NCP_Water_filters_installed_within_date__c';
import QA_SURVEY_LOCATION_CLEAN_OR_PRESENTABLE_FOR_WPS from '@salesforce/schema/QA_Survey__c.Location_clean_presentable_for_WPS__c';
import QA_SURVEY_ARE_THREE_LOCATION_PHOTOS_IN_SALSEFORCE from  '@salesforce/schema/QA_Survey__c.Are_Three_Location_Photos_in_Salesforce__c';
import { ExtraTypeInfo } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import Id from '@salesforce/user/Id';
export default class QaSurveyEditLwc extends NavigationMixin(LightningElement) {
    /* QA Survey-relaed object/field details */
    @track  qaAccountName       = QA_SURVEY_ACCOUNT_NAME_FIELD.fieldApiName;
    @track  qaApi               = QA_SURVEY_OBJECT.objectApiName;
    @track  qaVenue             = QA_SURVEY_VENUE_FIELD.fieldApiName;
    @track  qaVisitDate         = QA_SURVEY_VISIT_DATE_FIELD.fieldApiName;
    @track qaconfirmedta = QA_SURVEY_CONFIRMED_TA.fieldApiName;
    /*Added as a part of NCPSL-23993*/
    @track qaBrandedPaper = QA_SURVEY_BRANDED_PAPER.fieldApiName;
    @track qaBrandMarketing = QA_SURVEY_BRAND_MARKETING_CURRENT_AND_APPROVED.fieldApiName;
    @track qaMenuBoard = QA_SURVEY_MENU_BOARD_IS_PROPERLY_BRANDED.fieldApiName;
    @track qaOnlyApproved = QA_SURVEY_ONLY_APPROVED_BEVERAGE_INGREDIENTS_USED.fieldApiName;
    @track qaBeverage = QA_SURVEY_BEVERAGE_PREP_INSTRUCTIONS_FOLLOWED.fieldApiName;
    @track qaCoffee= QA_SURVEY_COFFEE_IS_FRESH_AND_TIMERS_ARE_BEING_USED.fieldApiName;
    @track qaWater = QA_SURVEY_WATER_FILTERS_INSTALLED_AND_WITHIN_DATE.fieldApiName;
    @track qaLocation = QA_SURVEY_LOCATION_CLEAN_OR_PRESENTABLE_FOR_WPS.fieldApiName;
    @track qaAreThreeLocation= QA_SURVEY_ARE_THREE_LOCATION_PHOTOS_IN_SALSEFORCE.fieldApiName;
    @track isOpenModal = true;
    @api    acctId;
    @api userId = Id;
    /*---Updated as a part of NCPSL-24252---*/
    @track  activeSections      = ['QA_Visit_Information','Brand_Marketing','Menu_Board','Beverage_Ingredients','Beverage_Quality','Beverage_Preparation','Coffee_Freshness','Branded_Paper','Water_Filters','Trade_Asset','Site_Condition','Location_Photos','Comments'];
    @track  general;
    @track  loaded              = false;
    @track  sections;
    @track  showAddInfoModal    = false;
    @track  curQuestion;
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
    @api lookupValueDefault = '';
    @api objectNameNew='Venue__c';
    @api fieldNameNew='Name';
    @api objectApiName = 'QA_Survey__c';
    @api searchRecords=[];
    @api LoadingText=false;
    @api selectRecordId = '';
    @api selectRecordName;
    @api Label='Venue';
    @api required = false;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track messageFlag = false;
    @track iconFlag = false;
    @track clearIconFlag = false;
    @track inputReadOnly = false;
    bflag = false;
    @api repAccounts;
    @api repAccId;
    @api value= '';
    @api lookupFieldApi = 'Venue__c';
    @api currentText;
    @api venueField;
    @api accRecId;
    @api fName;
    @api iconDisplay=false;
    @api venueResult;
    @api venueName;
    @api visitDate;
    @api booleanVar=false;
    @track label;//Updated to  track
    @api confirmedta; /*Added as a part of NCPSL-22838*/
    /*Added as a part of NCPSL-23993*/
    @api brandedpaper;
    @api brandmarketing;
    @api menuboard;
    @api approvedbev;
    @api beverageprep;
    @api coffeeisfresh;
    @api waterfilters;
    @api locationwps;
    @api arethreelocation;
    // ================= NCPSL-24736 START =================
    filesByQuestion = {};          // Existing files (from Apex)
    uploadedFilesByQuestion = {}; // Files uploaded in this Edit session
    originalFileName;               //  Store the file uploaded name
    uploadedFileIds = new Set();  // Track uploaded docIds (rename only these)
    // ================= NCPSL-24736 END =================
 
@wire(getRecord, { recordId: '$acctId', fields:[VENUE_FIELD]})
venue;
get name(){
 this.venueResult= getFieldValue(this.venue.data,VENUE_FIELD);
if(this.currentText === null || this.currentText === undefined){
    this.currentText = this.venue.data.id;
    this.selectRecordName = this.venueResult;
}
  return getFieldValue(this.venue.data,VENUE_FIELD);
}
@wire(getRecord, { recordId: '$acctId', fields:[QA_SURVEY_ACCOUNT_NAME_FIELD]})
account;
get accName(){
 this.accRecId= getFieldValue(this.account.data,QA_SURVEY_ACCOUNT_NAME_FIELD);
  return getFieldValue(this.account.data,QA_SURVEY_ACCOUNT_NAME_FIELD);
}
/*Added as a part of NCPSL-22838*/ /* Updated the below code as part of NCPSL-23993*/
@wire(getRecord, { recordId: '$acctId', fields:[QA_SURVEY_CONFIRMED_TA, 
    QA_SURVEY_BRANDED_PAPER, QA_SURVEY_BRAND_MARKETING_CURRENT_AND_APPROVED, 
    QA_SURVEY_MENU_BOARD_IS_PROPERLY_BRANDED, QA_SURVEY_ONLY_APPROVED_BEVERAGE_INGREDIENTS_USED, 
    QA_SURVEY_BEVERAGE_PREP_INSTRUCTIONS_FOLLOWED, QA_SURVEY_COFFEE_IS_FRESH_AND_TIMERS_ARE_BEING_USED, 
    QA_SURVEY_WATER_FILTERS_INSTALLED_AND_WITHIN_DATE, QA_SURVEY_LOCATION_CLEAN_OR_PRESENTABLE_FOR_WPS, 
    QA_SURVEY_ARE_THREE_LOCATION_PHOTOS_IN_SALSEFORCE]})
qaRecord({ error, data }) {
    if (data) {
        this.confirmedta = getFieldValue(data, QA_SURVEY_CONFIRMED_TA);
        /*Added as a part of NCPSL-23993*/
        this.brandedpaper = getFieldValue(data, QA_SURVEY_BRANDED_PAPER);
        this.brandmarketing = getFieldValue(data, QA_SURVEY_BRAND_MARKETING_CURRENT_AND_APPROVED);
        this.menuboard = getFieldValue(data, QA_SURVEY_MENU_BOARD_IS_PROPERLY_BRANDED);
        this.approvedbev = getFieldValue(data, QA_SURVEY_ONLY_APPROVED_BEVERAGE_INGREDIENTS_USED);
        this.beverageprep = getFieldValue(data, QA_SURVEY_BEVERAGE_PREP_INSTRUCTIONS_FOLLOWED);
        this.coffeeisfresh = getFieldValue(data, QA_SURVEY_COFFEE_IS_FRESH_AND_TIMERS_ARE_BEING_USED);
        this.waterfilters = getFieldValue(data, QA_SURVEY_WATER_FILTERS_INSTALLED_AND_WITHIN_DATE);
        this.locationwps = getFieldValue(data, QA_SURVEY_LOCATION_CLEAN_OR_PRESENTABLE_FOR_WPS);
        this.arethreelocation = getFieldValue(data, QA_SURVEY_ARE_THREE_LOCATION_PHOTOS_IN_SALSEFORCE);
        // Call visibility logic if sections are already loaded
        if (this.sections) {
            this.processFieldVisibility();
        }
    } else if (error) {
        console.error('Error fetching QA Survey fields:', error);
    }
}
connectedCallback() {
    getSections( {} )
        .then( ret => {
            if ( ret != null ) {
                this.sections = ret;

                /*---Adding this as part of NCPSL-23993---*/
                    /*---Commented as a part of NCPSL-24252---*/
                //   const instruction = ' - Note: If answer is "NO" for main questions, identify which of the follow up questions best describes the issue or observation at this location? Answer Yes or No and provide supporting photos for all non-compliant items.';
                    /*Updated as a part of NCPSL-23993*/          
                    if (this.confirmedta !== undefined && this.brandedpaper !== undefined &&
                        this.brandmarketing !== undefined && this.menuboard !== undefined &&
                        this.coffeeisfresh !== undefined && this.waterfilters !== undefined &&
                        this.approvedbev !== undefined && this.beverageprep !== undefined &&
                        this.locationwps !== undefined && this.arethreelocation !== undefined) {
                        this.processFieldVisibility();
                         // ================= NCPSL-24736 Start =================
                        if (this.acctId) {
                            this.loadExistingFiles();
                        }
                        // ================= NCPSL-24736 END =================
                    } 
                /*---Updated as a part of NCPSL-24252---*/
                this.sections.forEach(section => {
                    section.showNoteAfter = (section.api === 'QA_Visit_Information');
                    //Adding below line as part of NCPSL-24498  
                    section.showNoteBefore = (section.api === 'QA_Visit_Information');
                    if(section.api ==='Brand_Marketing' || section.api ==='Menu_Board' || section.api ==='Beverage_Ingredients' || 
                        section.api ==='Beverage_Quality' || section.api ==='Beverage_Preparation' || section.api ==='Coffee_Freshness' || 
                        section.api ==='Branded_Paper' || section.api ==='Water_Filters' || section.api ==='Trade_Asset' || 
                        section.api ==='Site_Condition' || section.api ==='Location_Photos' || section.api ==='Comments'){
                    let showEquipment = false;
                    /*---Adding this as part of NCPSL-23993---*/
                    /*---Commented as a part of NCPSL-24252---*/
                   // section.label = 'Survey Questions' + instruction;
                        section.fields.forEach(field => {

                            if (field.api === 'Measuring_Beverage_Quality__c') {
                                field.disabled=true;
                            }

                            // Toggle Equipment_Type__c visibility
                            if (field.api === 'Confirmed_TA_at_location_match_SN_on_Acc__c' && this.confirmedta.data.fields.Confirmed_TA_at_location_match_SN_on_Acc__c.value ==='No') {
                                let showEquipment = true;                       
                                section.fields.forEach(f => {
                                    if (f.api === 'Equipment_Type__c') {
                                        f.hideField = !showEquipment; 
                                    }
                                });
                            }
                        });
                    }
                }); 
               
                this.sections = [...this.sections];
            } // Refresh UI
            else {
                this.dispatchEvent( new ShowToastEvent( {
                    title   : 'The QA Survey object is not set u',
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
            this.template.querySelector("[data-id='modalScreen']").classList.remove('slds-hide');
        } );
}
    //Adding below new logic
    //added as part of NCPSL_23993
    processFieldVisibility() {
        let showEquipment = false;
        let brandedPaperNo = false;
        let brandmarketingNo = false;
        let menuboardNo = false;
        let approvedbevNo = false;
        let beverageprepNo = false;
        let coffeeisfreshNo = false;
        let waterfiltersNo = false;
        let locationwpsNo = false;
        let arethreelocationNo = false;
    
        const confirmedTAValue = this.confirmedta;
        const brandedPaperValue = this.brandedpaper;
        const brandmarketingValue = this.brandmarketing;
        const menuboardValue = this.menuboard;
        const approvedbevValue = this.approvedbev;
        const beverageprepValue = this.beverageprep;
        const coffeeisfreshValue = this.coffeeisfresh;
        const waterfiltersValue = this.waterfilters;
        const locationwpsValue = this.locationwps;
        const arethreelocationValue = this.arethreelocation;
    
        if (confirmedTAValue === 'No') {
            showEquipment = true;
        }
    
        if (brandedPaperValue === 'No') {
            brandedPaperNo = true;
        }
        if (brandmarketingValue === 'No') {
            brandmarketingNo = true;
        }
        if (menuboardValue === 'No') {
            menuboardNo = true;
        }
        
        if (approvedbevValue === 'No') {
            approvedbevNo = true;
        }
        
        if (beverageprepValue === 'No') {
            beverageprepNo = true;
        }
        
        if (coffeeisfreshValue === 'No') {
            coffeeisfreshNo = true;
        }
        
        if (waterfiltersValue === 'No') {
            waterfiltersNo = true;
        }
        
        if (locationwpsValue === 'No') {
            locationwpsNo = true;
        }
        
        if (arethreelocationValue === 'No') {
            arethreelocationNo = true;
        }
    
        if (this.sections && Array.isArray(this.sections)) {
            this.sections.forEach(section => {
                /*---Updated as a part of NCPSL-24252---*/
                if (section.api ==='Brand_Marketing' || section.api ==='Menu_Board' || section.api ==='Beverage_Ingredients' || 
                    section.api ==='Beverage_Quality' || section.api ==='Beverage_Preparation' || section.api ==='Coffee_Freshness' || 
                    section.api ==='Branded_Paper' || section.api ==='Water_Filters' || section.api ==='Trade_Asset' || 
                    section.api ==='Site_Condition' || section.api ==='Location_Photos' || section.api ==='Comments') {
                    section.fields.forEach(field => {
                        field.isSubQuestion = false;
                        if (field.api === 'Equipment_Type__c') {
                            field.hideField = !showEquipment;
                        }
                        if (
                            field.api === 'Branded_paper_not_used_for_cold_drinks__c' ||
                            field.api === 'Branded_paper_is_not_used_for_hot_drinks__c'
                        ) {
                            field.hideField = !brandedPaperNo;
                            field.hideUpload = !brandedPaperNo;
                            field.isSubQuestion = true;
        
                        }
                        if (field.api === 'Mkgt_materials_are_not_current_approved__c'||
                            field.api === 'Required_WPS_not_to_display_standards__c' ||
                            field.api === 'Wrong_seasonal_promo_displayed__c' ||
                            field.api === 'Unauthorized_use_of_the_SBUX_logo__c' ||
                            field.api === 'SBUX_merch_or_bev_products_are_sold__c' ||
                            field.api === 'SBUX_logo_apron_or_SBUX_green_apron_worn__c' 
                           ){
                            field.hideField = !brandmarketingNo;
                            field.hideUpload = !brandmarketingNo;
                            field.isSubQuestion = true;

                        }
                        if (field.api === 'Does_not_have_right_brand_representation__c'||
                            field.api === 'Operator_identity_not_present__c' ||
                            field.api === 'Beverages_not_listed_correctly__c' 
                           ){
                            field.hideField = !menuboardNo;
                            field.hideUpload = !menuboardNo;
                            field.isSubQuestion = true;

                        } 
                        if (field.api === 'Non_approved_ingredients_are_being_used__c' 
                            || field.api === 'Non_SBUX_coffee_brand_is_being_served__c'){
                                field.hideField = !approvedbevNo;
                                field.hideUpload = !approvedbevNo;
                                field.isSubQuestion = true;

                            } 
                            if (field.api === 'Beverage_build_is_incorrect__c' 
                                || field.api === 'Beverage_standards_not_being_followed__c'
                                ||field.api === 'All_products_w_in_printed_expire_on_pkg__c'
                                ||field.api === 'Barista_handles_ice_while_making_drinks__c'
                                ||field.api === 'Equipment_and_bar_area_cleaning_is_poor__c'
                                ||field.api === 'Staff_training_materials_are_not_avail__c'
                                ||field.api === 'Frappuccino_unapproved_ice_scoop_used__c'
                                ){
                                    field.hideField = !beverageprepNo;
                                    field.hideUpload = !beverageprepNo;
                                    field.isSubQuestion = true;

                                } 
                                
                                if (field.api === 'Timer_for_fresh_brewed_coffee_are_absent__c'||
                                    field.api === 'Improper_coffee_bag_used_for_brew_volume__c' ||
                                    field.api === 'Brewed_drip_coffee_is_out_of_temp_range__c'
                                   ){
                                    field.hideField = !coffeeisfreshNo;
                                    field.hideUpload = !coffeeisfreshNo;
                                     field.isSubQuestion = true;

                                } 
                                if (field.api === 'Coffee_Brewer_water_filter_is_expired__c' 
                                    || field.api === 'Espresso_machine_water_filter_is_expired__c'
                                    ||field.api === 'Coffee_Brewer_water_filter_is_missing__c'
                                    ||field.api === 'Espresso_machine_water_filter_is_missing__c'){
                                        field.hideField = !waterfiltersNo;
                                        field.hideUpload = !waterfiltersNo;
                                        field.isSubQuestion = true;
                                    } 
                                    if (field.api === 'Location_does_not_meet_WPS_expectations__c'){
                                        field.hideField = !locationwpsNo;
                                        field.hideUpload = !locationwpsNo;
                                        field.isSubQuestion = true;
                                    }
                                    if (field.api === 'Location_photos_not_avail_in_Salesforce__c'){
                                        field.hideField = !arethreelocationNo;
                                        field.hideUpload = !arethreelocationNo;
                                        field.isSubQuestion = true;
                                    }
                                    if(field.api === 'Are_espresso_shots_to_quality__c' 
                                    || field.api === 'Tall_Caramel_Macchiato_prep_correct__c'
                                    ||field.api === 'Tall_Caffe_Latte_prep_temp_correct__c'){
                                      field.isSubQuestion = true;
                                    }
                    });
                }
            });
            
    
            this.sections = [...this.sections]; // Trigger reactivity
        } 
    }   //end of NCPSL-23993 
    
    /* handles data from account lookup field, venue and date field */
    /* This method is not required. Will remove after proper test */
    handleInputChange(event){
        if(event.target.fieldName!==''){
        this.booleanVar=true;
        this.fName= event.target.fieldName;
        if(this.fName==='Date_of_Visit__c'){
            this.visitDate=event.target.value;
        }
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
                    //console.log('in handle input');
                    //console.log('field.filesCompleted',field.filesCompleted);
                     /*---Adding this as part of NCPSL-23993---*/ 
                     field.isPhotoRequired =    
                        (field.value === 'No' && field.api === 'Confirmed_TA_at_location_match_SN_on_Acc__c') ||
                        (field.value === 'Yes' && field.isSubQuestion === true && field.filesCompleted===false);               
                        field.showMissing =
                        //Commenting below line as part of NCPSL-24498
                        /* (field.value === 'No' && field.isSubQuestion === false) || */
                        //Adding below line as part of NCPSL-24498
                           (field.value === 'No' && field.api === 'Confirmed_TA_at_location_match_SN_on_Acc__c') ||
                           (field.value === 'Yes' && field.isSubQuestion === true);   
                    
                    if (field.api === 'NCP_Brand_marketing_current_approved__c') {
                       // field.isPhotoRequired =fieldValue === 'No';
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

        // ================= NCPSL-24736 =================
        // Recompute file status after answer changes
        this.refreshFileStatus();
        // ================= NCPSL-24736 =================
    }
    handleChange(event){
        const field = event.target.name;
        if (field === 'Account_Name__c') {
            this.qaAccountName.value = event.target.value;
        } else if (field === 'Date_of_Visit__c') {
            this.qaVisitDate.value = event.target.value;
        }
        
    }
    resetDataOne() {
        this.venue.data='';
        this.iconFlag = true;
    }
    searchField(event) {
       var currentText = event.target.value;
        this.LoadingText = true;
        getResults({ ObjectName: this.objectNameNew, fieldName: this.fieldNameNew, value: currentText,accId:this.acctId,editAccId:this.acctId})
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
        var currentRecId=event.currentTarget.dataset.id;
        this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        this.clearIconFlag = true;
        this.selectRecordName = event.currentTarget.dataset.name;
        var selectName = event.currentTarget.dataset.name;
        this.venue.data=this.selectRecordName;
        this.selectRecordId = event.currentTarget.dataset.id;
        this.inputReadOnly = true;
        const selectedEvent = new CustomEvent('selected', { detail: {selectName,currentRecId}, });
        //Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }
    resetData() {
        this.venue.data = '';
        this.selectRecordId = '';
        this.inputReadOnly = false;
        this.clearIconFlag = false;
    }
 /* handles the form submission when saved at last. and also error handling */
 handleError(event) {
    event.preventDefault();
    let i=0;
    let j=0;
    //console.log('in handle error'); // NCPSL-24736
    const allFields=[];
    /*---Adding this as part of NCPSL-23993---*/
   let missingRequiredUploads = false;
    this.template.querySelector("[data-id='spinner']").classList.remove('slds-hide');
    this.template.querySelector("[data-id='modalScreen']").classList.add('slds-hide');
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
        if(this.acctId===''||this.acctId===null){
            j=j+1;
            allFields.push(this.qaAccountName);
        }
       if((this.visitDate==='' || this.visitDate===null)&& this.booleanVar===true){
            j=j+1;
            allFields.push(this.visitDate);
        }/*---Adding this as part of NCPSL-23993---*/
        if(missingRequiredUploads){
        this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
        this.template.querySelector("[data-id='modalScreen']").classList.remove('slds-hide');
            const evt = new ShowToastEvent({
                title:  '',
                message: 'Please upload supporting photos for non-compliant items.',
                variant: 'error'
            });
            this.dispatchEvent(evt);
           }
        if(allFields.length>0||this.venueField===''){
        this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
        this.template.querySelector("[data-id='modalScreen']").classList.remove('slds-hide');
        const evt = new ShowToastEvent({
            title:  '',
            message: 'Please fill all the Mandatory fields',
            variant: 'error'
        });
        this.dispatchEvent(evt);
    }/*Start of NCPSL-19361*/
    else if (this.messageFlag || this.currentText == undefined || this.currentText == null || (this.selectRecordName !== this.venueField)){            
        this.template.querySelector("[data-id='spinner']").classList.add('slds-hide');
        this.template.querySelector("[data-id='modalScreen']").classList.remove('slds-hide');
        const evt = new ShowToastEvent({
            title:  '',
            message: 'Please Select a Valid Venue for Account',
            variant: 'error'
        });
        this.dispatchEvent(evt);
       }
       /*End of NCPSL-19361*/
       /** Added &&missingRequiredUploads===false as part of NCPSL-23993 */
       else if(allFields.length===0 && this.visitDate!=='' && this.selectRecordName === this.venueField && (!this.messageFlag && this.currentText != undefined && this.currentText != null)&&missingRequiredUploads===false){
        this.template.querySelector('lightning-record-edit-form').submit();
    }
}
    
        /** This method is called after successful save of qAsurvey record */
    handleSave(evt)
    {
        let checkIn = false;
        this.recordId=evt.detail.id;
       /* stores info added to photos to be added after survey is complete. This code is used to check the respective checkbox only. Already the file is attached to the respective qaSurvey */
      // setTimeout(function(){ console.log('delay ...'); }, 3000);
      saveFilesInfo({ idParent: this.acctId, strQaSurveyImageArray: JSON.stringify(this.qaSurveyImageArray), newFlag:'false'}).then( ret => {
            if ( ret != null )
            {
                    this.bflag = ret;
                    venueSave({ qaId: this.recordId, venueId:this.currentText}).then(retVen => {
                    if((retVen === false || retVen === true) && this.bflag === true){
                                this.checkIn = true;
                                const evtNav = new ShowToastEvent({
                                title: 'QA Survey is Updated',
                                message: 'success',
                                variant: 'success'
                            });
                            this.dispatchEvent(evtNav);
                            setTimeout(()=>{
                            if(this.checkIn === true)
                            {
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
                             }, 300);
                            //this.template.querySelector("[data-id='form']").classList.add("slds-hide");
                    }
                }).catch(error => {
                    this.error = error;
                    //this is an exception which is thrown
                    console.log('error while save venue: '+console.log(this.error));
                });
                } else {
                    this.dispatchEvent( new ShowToastEvent( {
                        title   : 'There is an Error while Updating QA Survey',
                        variant : 'error',
                    } ), );
                    this.dispatchEvent( new CustomEvent('close') );
                }
            } ).catch(error => {
           //Logs error if any while saving the QA Survey
            this.error = error;
       });
    }

    /* shows a modal to include title, description, and question API to photo */
    handleFileUpload(evt) {
        evt.detail.files.forEach( f => {
            this.curDocId=f.documentId;
            this.strSuccessFlag=true;
            this.originalFileName = f.name; // Added as part of NCPSL-24736
            this.strSuccessMessage='File Uploaded Successfully';
            this.stagedFiles.push(f.documentId);
        } );
        //Commented the below line for not showing the imageTitle if we are uploading images multiple times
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
        });
        this.template.querySelector("[data-id='addInfoModal']").classList = '';
    }
    saveAddedInfo(evt) {
        evt.preventDefault();
        this.qaSurveyImageInfo={ id:'', title: '', description: '', question: '' };
        let imageTitle=this.template.querySelector('[data-id="imageTitle"]');
        let imageDesc=this.template.querySelector('[data-id="imageDesc"]');
        if(imageTitle.value==='' || imageDesc.value==='' || imageDesc===undefined){
            const evt = new ShowToastEvent({
                title:  '',
                message: 'Please fill all the Mandatory fields',
                variant: 'error'
            });
            this.dispatchEvent(evt);
        }else{
        this.qaSurveyImageInfo.id = this.curDocId;
        this.qaSurveyImageInfo.title = imageTitle.value;
        this.qaSurveyImageInfo.description = imageDesc.value;
        this.qaSurveyImageInfo.question = this.curQuestion;
        this.qaSurveyImageArray.push(this.qaSurveyImageInfo);
        // ================= NCPSL-24736 =================
        // Sync modal-uploaded file to status tracking
        if (!this.uploadedFilesByQuestion[this.curQuestion]) {
            this.uploadedFilesByQuestion[this.curQuestion] = [];
        }
        this.uploadedFilesByQuestion[this.curQuestion].push({
             id: this.qaSurveyImageInfo.id,
            //name: this.qaSurveyImageInfo.title
            name: this.originalFileName 
        });
        //console.log('before refresh');
        // Recalculate status
       this.refreshFileStatus();
        //console.log('afyer refresh');
        // ================= NCPSL-24736 =================

        // reset the below 3 values
        this.qaSurveyImageInfo={ id:'', title: '', description: '', question: '' };
        this.template.querySelector('[data-id="imageTitle"]').value = '';
        this.template.querySelector('[data-id="imageDesc"]').value='';
        this.template.querySelector("[data-id='addInfoModal']").classList = 'slds-hide';
        const evtNav = new ShowToastEvent({
            title: 'Document uploaded Successfully',
            message: 'success',
            variant: 'success'
        });
        this.dispatchEvent(evtNav);
        }
      //  return;
    }
    
    closePopUp() {
        this.template.querySelector("[data-id='addInfoModal']").classList = 'slds-hide';
    }
    /* handles opening/closing a section to track applicable value */
    handleSectionToggle() {
        // ..
    }
    handleCancel() {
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
    // ================= NCPSL-24736 =================
    loadExistingFiles() {
        return getExistingFiles({ qaId: this.acctId })
            .then(result => {
                const map = {};
                result.forEach(file => {
                    if (!map[file.question]) {
                        map[file.question] = [];
                    }
                    map[file.question].push({
                        id: file.id,
                        title: file.title // Question Label
                    });
                });
                this.filesByQuestion = map;
                this.refreshFileStatus();
            })
            .catch(err => console.error(err));
        }
    refreshFileStatus() {
        (this.sections || []).forEach(section => {
            (section.fields || []).forEach(field => {
                const hasExisting =
                    this.filesByQuestion?.[field.api]?.length > 0;

                const hasUploaded =
                    this.uploadedFilesByQuestion?.[field.api]?.length > 0;

                field.filesCompleted = hasExisting || hasUploaded;
                field.showMissing = field.isPhotoRequired && !field.filesCompleted;

                field.existingLine = hasExisting
                    ? this.filesByQuestion[field.api].map(f => f.title).join(', ')
                    : '';

                field.uploadedLine = hasUploaded
                    ? this.uploadedFilesByQuestion[field.api]
                        .map(f => f.name).join(', ')
                    : '';
            });
        });

        this.sections = [...this.sections];
    }

    // ================= NCPSL-24736 =================
}