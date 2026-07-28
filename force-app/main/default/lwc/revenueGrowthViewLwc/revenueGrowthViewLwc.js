import { LightningElement,api,wire,track } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import getRecordList from '@salesforce/apex/RevenueGrowthLWCController.getRecords';
import {
    FlowNavigationBackEvent,
    FlowNavigationNextEvent
  } from "lightning/flowSupport";

const NEWDEALFSCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Year 1 (Lbs)',
        fieldName: 'Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    }, {
        label: '% Yr 2 Growth over Yr 1',
        fieldName: 'Yr_2_Growth_over_Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }, {
        label: '% Yr 3 Growth over Yr 2',
        fieldName: 'Yr_3_Growth_over_Yr_2__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 4 Growth over Yr 3',
        fieldName: 'Yr_4_Growth_over_Yr_3__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 5 Growth over Yr 4',
        fieldName: 'Yr_5_Growth_over_Yr_4__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    },{
        label: 'Core (%)',
        fieldName: 'Core__c',
        type: 'number',
        cellAttributes: { alignment: 'left' },
        editable: true,
    }, {
        label: 'Specialty (%)',
        fieldName: 'Specialty__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    },{
        label: 'Limited (%)',
        fieldName: 'Limited__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }

];
const NEWDEALOFCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Year 1 (Lbs)',
        fieldName: 'Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    }, {
        label: '% Yr 2 Growth over Yr 1',
        fieldName: 'Yr_2_Growth_over_Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }, {
        label: '% Yr 3 Growth over Yr 2',
        fieldName: 'Yr_3_Growth_over_Yr_2__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 4 Growth over Yr 3',
        fieldName: 'Yr_4_Growth_over_Yr_3__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 5 Growth over Yr 4',
        fieldName: 'Yr_5_Growth_over_Yr_4__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    },{
        label: 'Core (%)',
        fieldName: 'Core__c',
        type: 'number',
        cellAttributes: { alignment: 'left' },
        editable: true,
    }, {
        label: 'Specialty (%)',
        fieldName: 'Specialty__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }

];
const NEWDEALNONCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Year 1 Annual Expected Revenue',
        fieldName: 'Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'currency',
        editable: false,
    }, {
        label: '% Yr 2 Growth over Yr 1',
        fieldName: 'Yr_2_Growth_over_Yr_1__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }, {
        label: '% Yr 3 Growth over Yr 2',
        fieldName: 'Yr_3_Growth_over_Yr_2__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 4 Growth over Yr 3',
        fieldName: 'Yr_4_Growth_over_Yr_3__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }, {
        label: '% Yr 5 Growth over Yr 4',
        fieldName: 'Yr_5_Growth_over_Yr_4__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true
    }
];

const EXISTINGDEALNONCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Annual Revenue',
        fieldName: 'Annual_Revenue__c',
        cellAttributes: { alignment: 'left' },
        type: 'currency',
        editable: false,
    }
];

const EXISTINGDEALFSCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Annual Lbs (Rolling 12 Months)',
        fieldName: 'Annual_LBS__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    }, {
        label: 'Avg. Weekly Lbs',
        fieldName: 'Avg_Weekly_LBS__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    },{
        label: 'Core (%)',
        fieldName: 'Core__c',
        type: 'number',
        cellAttributes: { alignment: 'left' },
        editable: true,
    }, {
        label: 'Specialty (%)',
        fieldName: 'Specialty__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    },{
        label: 'Limited (%)',
        fieldName: 'Limited__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }
];
const EXISTINGDEALOFCOLS = [
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Annual Lbs (Rolling 12 Months)',
        fieldName: 'Annual_LBS__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    }, {
        label: 'Avg. Weekly Lbs',
        fieldName: 'Avg_Weekly_LBS__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: false,
    },{
        label: 'Core (%)',
        fieldName: 'Core__c',
        type: 'number',
        cellAttributes: { alignment: 'left' },
        editable: true,
    }, {
        label: 'Specialty (%)',
        fieldName: 'Specialty__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }
];

const BRANDMIXCOLS =[
    {
        label: 'Product Category',
        fieldName: 'Product_Category__c',
        type: 'text',
        editable: false,
    }, {
        label: 'Core',
        fieldName: 'Core__c',
        type: 'number',
        cellAttributes: { alignment: 'left' },
        editable: true,
    }, {
        label: 'Specialty',
        fieldName: 'Specialty__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    },{
        label: 'Limited',
        fieldName: 'Limited__c',
        cellAttributes: { alignment: 'left' },
        type: 'number',
        editable: true,
    }
]

export default class RevenueGrowthViewLwc extends LightningElement {
    @api dealId;
    @track recordList;
    @api productMixType;
    @api recordTypeName;
    @api recordTypeId;
    @api availableActions = [];
    @api BackClick;
    @api dealType= 'Foodservice';
    draftValues=[];
    draftValuesMix=[];
    saveError=false;
    @api errorMessage;
    
    @wire(getRecordList, { productMix: '$productMixType', dealId: '$dealId'})
    wirelist;

    @api 
    get title(){        
        return this.productMixType + " Product Mix";
    }

    @api 
    get getcolumns(){
        if(this.recordTypeName!=null && this.recordTypeName!=undefined){
            if(this.recordTypeName.includes('New')){
                if (this.productMixType == 'Coffee'){
                    if(this.dealType == 'Foodservice'){
                        return NEWDEALFSCOLS;
                    } else {
                        return NEWDEALOFCOLS;
                    }                    
                } else {
                    return NEWDEALNONCOLS;
                }
            } else if(this.recordTypeName.includes('Existing')){
                if (this.productMixType == 'Coffee'){
                    if(this.dealType == 'Foodservice'){
                        return EXISTINGDEALFSCOLS;
                    } else {
                        return EXISTINGDEALOFCOLS;
                    }
                } else {               
                    return EXISTINGDEALNONCOLS;
                }
            } 
        } else {
            return NEWDEALCOLS;
        }         
    }

    get checkdraftVals(){
        return this.saveError;
    }

    handleSaveGrowthEntries(event){
        this.showSave;
        var records = event.detail.draftValues.slice().map((draftValue) => {
            const fields = Object.assign({}, draftValue);
            return {fields};
        });
        this.handleSave(records);                   
    }

    handleSave(records) {
        try{
            // Update all records in parallel thanks to the UI API
            const recordUpdatePromises = records.map((record) =>
                updateRecord(record)
            );
            Promise.all(recordUpdatePromises).then((values)=>{
                console.log('values-->',values);
                this.saveError = false;
                this.errorMessage = '';
                // Report success with a toast
                console.log('Success1');                                   
                this.draftValues =[];               
                // Display fresh data in the datatable
                refreshApex(this.wirelist);                
            })
            .catch((err)=>{     
                this.saveError = true;
                console.log('Error Occured-->',JSON.stringify(err.body.output.errors));
                this.errorMessage = err.body.output.errors[0].message;
            });
        } catch (error) {
            console.log('error save',JSON.stringify(error));
        }
    }

    handleNext() {
            if (this.availableActions.find((action) => action === "NEXT")) {
                const navigateNextEvent = new FlowNavigationNextEvent();
                this.dispatchEvent(navigateNextEvent);
            }
    }

    handlePrevious() {
            if (this.availableActions.find((action) => action === "BACK")) {
                if(this.BackClick == false){
                    this.BackClick = true;
                    const navigateBackEvent = new FlowNavigationNextEvent();
                    this.dispatchEvent(navigateBackEvent);
                  }else{
                  const navigateBackEvent = new FlowNavigationBackEvent();
                  this.dispatchEvent(navigateBackEvent);
                  }
            }
    }

}