import { LightningElement, wire, api } from 'lwc';
import generateRequestBody from '@salesforce/apex/AccountDuplicateCallout.generateRequestBody';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';
import { RefreshEvent } from 'lightning/refresh';
import ID_FIELD from '@salesforce/schema/Account.Id';
 
const FIELDS = [ID_FIELD];
 
export default class AccountDuplicateCheckAPI extends LightningElement {
    wrapperData;
    hideDatatable = true;
    showDatatable;
    hideHeading;
    handleError;
    errorMessage;
    isLoading = true;
    isShow = false;
    @api recordId;
    @api UpdateRecords;
 
    columns = [
        { label: 'S.No', fieldName: 'sNo', type: 'number', initialWidth: 50 },
        { label: 'Name', fieldName: 'accountname' },
        { label: 'SAP ID', fieldName: 'externalId' },
        { label: 'Shipping Country Code', fieldName: 'countryShortName' },
        { label: 'Shipping State', fieldName: 'administrativeAreas' },
        { label: 'Shipping ZIP', fieldName: 'postCodes' },
        { label: 'Shipping City', fieldName: 'Locality' },
        { label: 'Shipping Street', fieldName: 'thoroughfares' },
        { label: 'SalesArea', fieldName: 'salesArea' },
        { label: 'Company Code', fieldName: 'companyCodes' },
        { label: 'Overall Match', fieldName: 'matchingScoreString' }
    ];
 
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.loadWrapperData(data);
        } else if (error) {
            this.error = error;
        }
    }
 
    async loadWrapperData(accountData) {
        try {
            const result = await generateRequestBody({ recordIdStr: accountData.fields.Id.value });
            this.handleData(result);
        } catch (error) {
            this.handleErrorfinal(error.body.message);
        }
    }
 
    handleData(dataReceived) {
        this.wrapperData = dataReceived.map((item, index) => ({ ...item, sNo: index + 1 }));
        if (this.wrapperData && this.wrapperData.length > 0) {
            this.showDatatable = true;
            this.hideHeading = true;
            this.isLoading = false;
        } else {
            this.hideDatatable = false;
            this.isLoading = false;
        }
    }
 
    handleErrorfinal(errorMessage) {
        this.errorMessage = errorMessage;
        this.isLoading = false;
        this.handleError = true;
    }
 
    connectedCallback() {
        this.UpdateRecords = true;
        // Set a timeout
        setTimeout(() => {
            if (this.isLoading) {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Time Out',
                        message: 'Data is still loading. Please try again later.',
                        variant: 'info'
                    })
                );
            }
        }, 20000); // 20sec timeout
    }
 
    handleNextFlow() {
        // Navigate to the next screen of the flow
        this.UpdateRecords = true;
        const finishEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(finishEvent);
        //refresh the page
        this.dispatchEvent(new RefreshEvent());
        
    }
 
    handlecancelFlow() {
        // Close the flow
        this.UpdateRecords = false;
        const finishEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(finishEvent);
    }
}