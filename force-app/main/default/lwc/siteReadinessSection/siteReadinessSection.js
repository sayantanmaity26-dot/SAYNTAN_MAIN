import {  LightningElement,api,wire,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';
import getRecordFile from "@salesforce/apex/CustomLookupLwcController.getRelatedFilesByRecordId";
import getRecord from "@salesforce/apex/CustomLookupLwcController.fetchOppData";
import fetchOrderData from '@salesforce/apex/CustomLookupLwcController.fetchOrderData';
import fetchQuoteData from '@salesforce/apex/CustomLookupLwcController.fetchQuoteData';
import updateInstallationDate from '@salesforce/apex/CustomLookupLwcController.updateInstallDate';
import updateVirtualTraining from '@salesforce/apex/CustomLookupLwcController.updateVirtualTraining';
import updateInstallationNote from '@salesforce/apex/CustomLookupLwcController.updateInstallationNote';
import updatePhotoStatus from '@salesforce/apex/CustomLookupLwcController.updatePhotoStatus';
import NESTLE_ORDER_LOGO from '@salesforce/resourceUrl/OrderIcon'
import NESTLE_QUOTE_LOGO from '@salesforce/resourceUrl/QuoteIcon'
import NESTLE_DATE_LOGO from '@salesforce/resourceUrl/DateIcon'
import NESTLE_SITE_LOGO from '@salesforce/resourceUrl/SiteIcon'


export default class SiteReadinessSection extends NavigationMixin(LightningElement) {

    orderLogo = NESTLE_ORDER_LOGO;
    quoteLogo = NESTLE_QUOTE_LOGO;
    siteLogo = NESTLE_SITE_LOGO;
    dateLogo = NESTLE_DATE_LOGO;


    @api recordId;
    @track lstResult = []; // to store list of returned records   
    @track  hasRecords = false; 
    @track quoteLstResult = [];
    @track oppLstResult = [];
    @track hasQuoteRecords = false;
    @track hasFileRecords = false;
    @track name;
    @track installSite;
    @track installDate;
    @track installNotes;
    @track trainingDate;
    @track virtualTraining =[];
    allAttachments =[];
    value = [];


    get options() {
        return [
            { label: 'Brewed Coffee', value: 'Brewed Coffee' },
            { label: 'Espresso', value: 'Espresso' },
            { label: 'General', value: 'General' }
        ];
    }

    get selectedValues() {
        return this.value.join(';');
    }
    ValidatehandleClick(event){
        var statusValue= 'Validate';
        updatePhotoStatus({contentId:event.target.value,status:statusValue})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Photo Status Validated Successfully.',
                    variant: 'success'
                })
            );
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
        });
        this.LoadOpportunityFile();
    }
    rejectedhandleClick(event){
        var statusValue= 'reject';
        updatePhotoStatus({contentId:event.target.value,status:statusValue})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Photo Status Rejected Successfully.',
                    variant: 'success'
                })
            );
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
        });
        this.LoadOpportunityFile();
    }
    downloadFile(event){
        console.log('onclick');
        let urllink = event.target.value;
        console.log(event.target.value);

                this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url:urllink
                }
            }, false 
        );
    }

    @api
    removeOpportunityRefresh(){
        this.LoadOpportunity();
    }
    connectedCallback() {
        this.LoadOpportunity();
        this.LoadOpportunityFile();
        //this.LoadOrder();
        //this.LoadQuote();
        //this.LoadSiteReadiness();
    }
    getBaseUrl(){
        let baseUrl = 'https://'+location.host+'/';
        return baseUrl;
    }
    LoadOpportunityFile(){

        getRecordFile({recordId:this.recordId})
       .then(data => {
           if(data == null){

           }else{
        console.log('Inside File Opp');
        console.log(data);
        this.hasFileRecords=true;
        let baseUrl = this.getBaseUrl();
        this.allAttachments = Object.keys(data).map(item=>({"label":data[item].Title,
            "photoStatus":data[item].Photo_Status__c,
             "value": item,
             "url":`${baseUrl}sfc/servlet.shepherd/document/download/${item}`,
             "contentId" : data[item].Id,
             "Validated": (data[item].Photo_Status__c == 'Validate'? true:false),
             "Rejected": (data[item].Photo_Status__c == 'Reject'? true:false),
             "Pending":(data[item].Photo_Status__c == 'Pending'? true:false)
            }))
        }
       })
       .catch(error => {
           console.log('Errorured:- '+error.body.message);
       });
   }
    LoadOpportunity(){
        getRecord({oppId:this.recordId})
       .then(result => {
        console.log('show load Opportinity');
        console.log(result);
        this.oppLstResult = JSON.parse(JSON.stringify(result)); 
        this.installDate = this.oppLstResult[0].Pending_Installation_Date__c;
        this.installNotes = this.oppLstResult[0].Note_SiteReadyForInstallaiotn__c;
        this.trainingDate = this.oppLstResult[0].Pending_Training_Date__c;
        this.installSite = this.oppLstResult[0].Account_Name_Apex__c;
        this.name = this.oppLstResult[0].Name; 
        var str =String(this.oppLstResult[0].Virtual_Training_Type__c) ;
        if(str.includes("Brewed Coffee")){
            this.value.push('Brewed Coffee');
        }if(str.includes("Espresso")){
            this.value.push('Espresso');
        }if(str.includes("General")){
            this.value.push('General');
        }
        console.log(str);
        console.log(this.value);
       })
       .catch(error => {
           console.log('Errorured:- '+error.body.message);
       });
   }
    onChangeInstallDate(e){
        this.installDate = e.detail.value;
    }
    onChangeTrainingDate(e){
        this.trainingDate = e.detail.value;   
    }
    onChangeInstallNote(e){
        this.installNotes = e.detail.value;
    }

    submitInstalltionNote(e){
        
        updateInstallationNote({oppId:this.recordId,installNote:this.installNotes})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Installation Notes Successfully Updated.',
                    variant: 'success'
                })
            );
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Error on update",
                  message: this.error.body.message,
                  variant: "error"
                })
              );
        });
    }
    submitInstalltionDate(e){
        console.log(this.recordId);
        console.log(this.installDate);
        var dateField = 'Install';
        updateInstallationDate({oppId:this.recordId,installDate:this.installDate,dateFieldName: dateField})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Installation Date Successfully Updated.',
                    variant: 'success'
                })
            );
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Error on update",
                  message: this.error.body.message,
                  variant: "error"
                })
              );
        });
    }

    submitTrainingDate(e){
        console.log(this.recordId);
        console.log(this.trainingDate);
        var dateField = 'Training';
        updateInstallationDate({oppId:this.recordId,installDate:this.trainingDate,dateFieldName: dateField})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Training Date Successfully Updated.',
                    variant: 'success'
                })
            );
            
        })
        .catch(error => {
            this.error = error;
            console.log(error);
            this.error = error;
            console.log(error);
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Error on update",
                  message: this.error.body.message,
                  variant: "error"
                })
              );
        });
    }

    handleChange(e) {
        this.value = e.detail.value;
        console.log(this.value);
    }
    UpdateVThandleClick(e){
        updateVirtualTraining({oppId:this.recordId,virtualType:this.value})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Virtual Training Type Successfully Updated.',
                    variant: 'success'
                })
            );
            
        })
        .catch(error => {
            this.error = error;
            console.log(error);
            console.log(this.error.body.message);
           this.dispatchEvent(
                new ShowToastEvent({
                  title: "Error on update",
                  message: this.error.body.message,
                  variant: "error"
                })
              );
        });
    }

    @wire(fetchOrderData, { oppId: '$recordId' })
     searchResult(value) {
        //console.log(this.defaultRecordId);
        const { data, error } = value; // destructure the provisioned value
        if (data) {
             this.hasRecords = data.length == 0 ? false : true; 
             this.lstResult = JSON.parse(JSON.stringify(data)); 
         }
        else if (error) {
            console.log('(error---> ' + JSON.stringify(error));
         }
    };

    @wire(fetchQuoteData, { oppId: '$recordId' })
     searchvalue(value) {
        //console.log(this.defaultRecordId);
        const { data, error } = value; // destructure the provisioned value
        if (data) {
             this.hasQuoteRecords = data.length == 0 ? false : true; 
             this.quoteLstResult = JSON.parse(JSON.stringify(data)); 
             //console.log('Inside Quote');
             //console.log(quoteLstResult);
         }
        else if (error) {
            console.log('(error---> ' + JSON.stringify(error));
         }
    };

   /* @wire(getRecord, {oppId: "$recordId"})
      opportunity(value) {
        //console.log(this.defaultRecordId);
        const { data, error } = value; // destructure the provisioned value
        if (data) {
            console.log(data);
             this.oppLstResult = JSON.parse(JSON.stringify(data)); 
             this.installDate = this.oppLstResult[0].Pending_Installation_Date__c;
             this.trainingDate = this.oppLstResult[0].Pending_Training_Date__c;
             this.installSite = this.oppLstResult[0].Install_Site__c;
             this.name = this.oppLstResult[0].Name; 
             this.virtualTraining = this.oppLstResult[0].Virtual_Training_Type__c.split(";"); 
             //console.log(this.virtualTraining);
         }
        else if (error) {
            console.log('(error---> ' + JSON.stringify(error));
         }
    };*/
}