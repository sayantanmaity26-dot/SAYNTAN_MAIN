import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import powerBIURL from '@salesforce/label/c.PowerBIURLforTicketsandWorkOrder';

const FIELDS = [
    'Account.Name',
    'Account.SAP_Ext_ID__c',
    'Account.RecordTypeId',
    'Account.RecordType.Name'
];

export default class PowerbiTicketsAndWorkOrder extends LightningElement {
    @api flexipageRegionWidth;
    @api recordId;
    fullUrl;
    theFrameWidth;
    accExtId;
    acc;
    accName;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    account({ error, data }) {
        if (data) {
            this.acc = data;
            this.accExtId = this.acc.fields.SAP_Ext_ID__c.value;
            this.accName = this.acc.fields.Name.value;

            console.log('Account Name:', this.accName);
            console.log('Account Ext ID:', this.accExtId);
        } else if (error) {
            console.error('getRecord error:', JSON.stringify(error));
        }
    }

    label = { powerBIURL };

    connectedCallback() {
        // Do Nothing
    }

    renderedCallback() {
        console.log('account value:' + this.accExtId);

        if (this.accExtId) {
            this.fullUrl = `${this.label.powerBIURL}%27${this.accExtId}%27`;
        }

        console.log('Workorder final URL:', this.fullUrl);

        const frame = this.template.querySelector('iframe');
        if (frame) {
            this.theFrameWidth = frame.offsetWidth + 'px';
        }
    }
}