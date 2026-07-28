import {  LightningElement,api,wire,track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';
import getRecordFile from "@salesforce/apex/CustomLookupLwcController.getRelatedFilesByRecordId";
import getchecklistRecordFile from "@salesforce/apex/CustomLookupLwcController.getChecklistRelatedFilesByRecordId";
import getRecord from "@salesforce/apex/CustomLookupLwcController.fetchOppData";
import updatePhotoStatus from '@salesforce/apex/CustomLookupLwcController.updatePhotoStatus';
import NESTLE_SITE_LOGO from '@salesforce/resourceUrl/SiteIcon';

export default class IsSiteReadinessSection extends NavigationMixin(LightningElement) {

    siteLogo = NESTLE_SITE_LOGO;

    @api recordId;
    @track hasFileRecords = false;
    @track hasChecklistFileRecords =false;
    @track allAttachments =[];
    @track prechecklistAttachment = [];


    ValidatehandleClick(event){
        var statusValue= 'Validated';
        updatePhotoStatus({contentId:event.target.value,status:statusValue})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Photo Status Validated Successfully.',
                    variant: 'success'
                })
            );
            this.LoadOpportunityFile();
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
        });
        //this.LoadOpportunityFile();
    }
    rejectedhandleClick(event){
        var statusValue= 'Rejected';
        updatePhotoStatus({contentId:event.target.value,status:statusValue})
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Photo Status Rejected Successfully.',
                    variant: 'success'
                })
            );
            this.LoadOpportunityFile();
            // Display fresh data in the form
        })
        .catch(error => {
            this.error = error;
            console.log(error);
        });
       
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
        this.LoadOpportunityFile();
        this.LoadChecklistFile();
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
             "Validated": (data[item].Photo_Status__c == 'Validated'? true:false),
             "Rejected": (data[item].Photo_Status__c == 'Rejected'? true:false),
             "Pending":(data[item].Photo_Status__c == 'Pending'? true:false),
             "buttonDisable":(data[item].Photo_Status__c != 'Pending'? true:false)
            }))
        }
       })
       .catch(error => {
           console.log('Errorured:- '+error.body.message);
       });
   }

   LoadChecklistFile(){
    getchecklistRecordFile({recordId:this.recordId})
   .then(data => {
       if(data == null){

       }else{
    console.log('Inside File Opp');
    console.log(data);
    this.hasChecklistFileRecords=true;
    let baseUrl = this.getBaseUrl();
    this.prechecklistAttachment = Object.keys(data).map(item=>({"label":data[item].Title,
        "photoStatus":data[item].Photo_Status__c,
         "value": item,
         "url":`${baseUrl}sfc/servlet.shepherd/document/download/${item}`,
         "contentId" : data[item].Id,
        }))
    }
   })
   .catch(error => {
       console.log('Errorured:- '+error.body.message);
   });
}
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