/*import { LightningElement, api, wire, track } from 'lwc';
import { getRecord} from 'lightning/uiRecordApi';
import powerBIURL from '@salesforce/label/c.PowerBIURL';
const FIELDS = [
    'Account.Name',
    'Account.SAP_Ext_ID__c',
    'Account.RecordTypeId',
    'Account.RecordType.Name'
];
export default class IFrameEmbedLWC extends LightningElement {
     @api flexipageRegionWidth;
     @api recordId;
     fullUrl;
     theFrameWidth;
     accExtId;
     acc;
    @wire(getRecord, {recordId: '$recordId', fields: FIELDS})
    account({error,data}){
        if(data){
            this.acc = data;
            this.accExtId = this.acc.fields.SAP_Ext_ID__c.value;
            console.log('Account Ext ID:',this.accExtId);
        }else if(error){
            // do nothing
        }
    }
    
    label ={
        powerBIURL
    };

    connectedCallback() {
        //Do Nothing
     }

    renderedCallback() {
        console.log('account value' + this.accExtId);
        this.fullUrl =this.label.powerBIURL+'\''+this.accExtId+'\'';
        this.theFrameWidth = this.template.querySelector('iframe').offsetWidth + 'px';
    }
}*/
import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import powerBIURL from '@salesforce/label/c.PowerBIURL';

const FIELDS = [
    'Account.Name',
    'Account.SAP_Ext_ID__c',
    'Account.RecordTypeId',
    'Account.RecordType.Name'
];

export default class IFrameEmbedLWC extends LightningElement {
    @api flexipageRegionWidth;
    @api recordId;
    fullUrl;
    theFrameWidth;
    accExtId;
    acc;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    account({ error, data }) {
        if (data) {
            this.acc = data;
            this.accExtId = this.acc.fields.SAP_Ext_ID__c.value;
            this.accName = this.acc.fields.Name.value;
            console.log('Account Name:', this.accName);
            console.log('Account Ext ID:', this.accExtId);
        } else if (error) {
            // handle error
        }
    }

    label = {
        powerBIURL
    };

    connectedCallback() {
        // Do Nothing
    }

    renderedCallback() {
        console.log('account value:' + this.accExtId);
        if (this.accExtId) {
            this.fullUrl = `${this.label.powerBIURL}%27${this.accExtId}%27`;
        } 
        console.log('URL:', this.fullUrl);
        this.theFrameWidth = this.template.querySelector('iframe').offsetWidth + 'px';
    }
}