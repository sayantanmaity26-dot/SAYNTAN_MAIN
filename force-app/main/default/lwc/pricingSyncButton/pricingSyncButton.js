import { LightningElement,api,wire } from 'lwc';
import updatePricing from '@salesforce/apex/PricingUpdateController.updatePricing';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecord } from 'lightning/uiRecordApi';
import ID_FIELD from '@salesforce/schema/Account.Id';

const FIELDS = [ID_FIELD];
 
export default class PricingSyncButton extends LightningElement {
    @api recordId;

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
            const result = await  updatePricing({accountId: accountData.fields.Id.value });
            console.log('result' +result );
            if(result == 'Success'){
            this.showToast('Success', 'Pricing updated successfully', 'success');
            this.dispatchEvent(new CloseActionScreenEvent());
            }
            else if(result == 'No Records'){
            this.showToast('No Records Found', 'No Records please check with system admin','error');
            this.dispatchEvent(new CloseActionScreenEvent());
            }
            
        } catch (error) 
        {
            console.error('Error fetching data:', error);
            this.showToast('Error', 'Failed to update pricing', 'error');
            this.dispatchEvent(new CloseActionScreenEvent());
            
        }
    }
 
    showToast(title, message, variant) {
        const toastEvent = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(toastEvent);
    }
}