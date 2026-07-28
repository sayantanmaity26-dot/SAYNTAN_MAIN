import { LightningElement,wire,api } from 'lwc';
import getLists from '@salesforce/apex/CustomerTradeCreationControllerLWC.getLists';
import { refreshApex } from '@salesforce/apex';
import { updateRecord } from 'lightning/uiRecordApi';
import {FlowNavigationBackEvent,FlowNavigationNextEvent} from "lightning/flowSupport";

const existingcols = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false
    }, {
        label: 'Proposed Discount % Off List',
        fieldName: 'Proposed_Discount_Off_List__c',
        type: 'number',
        editable: true
    }, {
        label: 'Coffee Volume Rebate ($/R&G Lb)',
        fieldName: 'Coffee_Volume_Rebate_R_G_Lb__c',
        type: 'currency',
        editable: true
    }, {
        label: 'Non-Coffee Rebate (% of NPS)',
        fieldName: 'Non_Coffee_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    }, {
        label: 'Contract Marketing Support (% of NPS)',
        fieldName: 'Contract_Marketing_Support_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Contract Marketing Support ($/R&G Lb)',
        fieldName: 'Contract_Marketing_Support_R_G_Lb__c',
        type: 'currency',
        editable: true
    },{
        label: 'Equipment Allowance ($/R&G Lb)',
        fieldName: 'Equipment_Allowance_R_G_Lb__c',
        type: 'currency',
        editable: true
    },{
        label: 'Teavana Rebate (% of NPS)',
        fieldName: 'Teavana_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Coffee Growth Rebate ($/LB)',
        fieldName: 'Coffee_Growth_Rebate_LB__c',
        type: 'currency',
        editable: true
    },{
        label: 'Coffee Growth Rebate (% of NPS)',
        fieldName: 'Coffee_Growth_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Tiered Rebate (% of NPS)',
        fieldName: 'Tiered_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Contract Marketing Annual Cost',
        fieldName: 'Contract_Marketing_Annual_Cost__c',
        type: 'currency',
        editable: true
    },{
        label: 'Equipment Allowance Annual Cost',
        fieldName: 'Equipment_Allowance_Annual_Cost__c',
        type: 'currency',
        editable: true
    }
];
const newcols = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false
    }, {
        label: 'Proposed Discount % Off List',
        fieldName: 'Proposed_Discount_Off_List__c',
        type: 'number',
        editable: true
    }, {
        label: 'Coffee Volume Rebate ($/R&G Lb)',
        fieldName: 'Coffee_Volume_Rebate_R_G_Lb__c',
        type: 'currency',
        editable: true
    }, {
        label: 'Non-Coffee Rebate (% of NPS)',
        fieldName: 'Non_Coffee_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    }, {
        label: 'Contract Marketing Support (% of NPS)',
        fieldName: 'Contract_Marketing_Support_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Contract Marketing Support ($/R&G Lb)',
        fieldName: 'Contract_Marketing_Support_R_G_Lb__c',
        type: 'currency',
        editable: true
    },{
        label: 'Equipment Allowance ($/R&G Lb)',
        fieldName: 'Equipment_Allowance_R_G_Lb__c',
        type: 'currency',
        editable: true
    },{
        label: 'Teavana Rebate (% of NPS)',
        fieldName: 'Teavana_Rebate_of_NPS__c',
        type: 'number',
        editable: true
    },{
        label: 'Contract Marketing Year 1',
        fieldName: 'Contract_Marketing_Year_1__c',
        type: 'currency',
        editable: true
    },{
        label: 'Contract Marketing Ongoing Annual',
        fieldName: 'Contract_Marketing_Ongoing_Annual__c',
        type: 'currency',
        editable: true
    },{
        label: 'Equipment Allowance Year 1',
        fieldName: 'Equipment_Allowance_Year_1__c',
        type: 'currency',
        editable: true
    },{
        label: 'Equipment Allowance Ongoing Annual',
        fieldName: 'Equipment_Allowance_Ongoing_Annual__c',
        type: 'currency',
        editable: true
    }
];

export default class CreateCustomerTradeLwc extends LightningElement {

    @api dealId;
    @api BackClick;
    @api CustomerTradeType;
    @api availableActions = [];
    draftValues = [];

    @api 
    get getcolumns(){
        if(this.CustomerTradeType !=undefined && this.CustomerTradeType != null){
            if(this.CustomerTradeType.includes('New')){
                return newcols;
            }else{
                return existingcols;
            }

        }else{
            return newcols;
        }
    }

    @wire(getLists, { DealId: '$dealId' ,CustomerTradeType : '$CustomerTradeType' })
    customertrades;

    async handleSave(event) {
        const records = event.detail.draftValues.slice().map((draftValue) => {
            const fields = Object.assign({}, draftValue);
            return { fields };
        });
        this.draftValues = [];
        try {
            const recordUpdatePromises = records.map((record) =>
                updateRecord(record)
            );
            await Promise.all(recordUpdatePromises);
            await refreshApex(this.customertrades);
        } catch (error) {
            console.log(error.body.message);    
        }
    }
    handleNext() {
        if (this.availableActions.find((action) => action === "NEXT")) {
          const navigateNextEvent = new FlowNavigationNextEvent();
          this.dispatchEvent(navigateNextEvent);
        }
      }
      handleBack() {
        if (this.availableActions.find((action) => action === "BACK")) {
            if(this.BackClick == false){
                this.BackClick = true;
                const navigateNextEvent = new FlowNavigationNextEvent();
                this.dispatchEvent(navigateNextEvent);
              }else{
              const navigateNextEvent = new FlowNavigationBackEvent();
              this.dispatchEvent(navigateNextEvent);
              }
        }
      }


}