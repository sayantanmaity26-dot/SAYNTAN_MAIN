import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import updateAccountRec from '@salesforce/apex/AccountOnboardingTrackerCallout.updateAccountRec';
import { CloseActionScreenEvent } from 'lightning/actions';

const FIELDS = ["Account.Id"];
const DELAY_TIME = 100; 

export default class LwcOnboardingTracker extends LightningElement {

    @api recordId;
    isLoading = false;
    acountId
    //spinnerText = "Please Wait Account Is Getting Updated !!"
     connectedCallback() {
        // console.log('connectedCallback >>>');
        setTimeout(() => {
            this.handleAsyncOperation();
        }, DELAY_TIME);
    }
   renderedCallback() {
       console.log('renderedCallback >>>');
       
    }
    async handleAsyncOperation() {
        //console.log('Inside handleAsyncOperation ');
        this.isLoading = true;
        updateAccountRec({ strAccountId: this.recordId})
            .then(result => {
                if (result === 'Success') {
                    this.isLoading = false;
                    this.showToast('Success!', 'Account Updated Successfully', 'success');
                    this.handleClose();
                     
                }else if (result === 'Customer Not Created') {
                    this.isLoading = false;
                    this.showToast('Error!', ' Account has not been processed yet. Please contact System Admin for support', 'error');
                    this.handleClose();
                     
                } 
                else {
                    this.isLoading = false;
                    this.showToast('Error!', 'Failed to Update Account, Please contact System Admin for support', 'error');
                    this.handleClose();
                }
            }
            )
            .catch(error => {
                this.isLoading = false;
                console.error(error);
                this.showToast('Error!', 'Failed to Update Account,Please contact System Admin for support', 'error');
                this.handleClose();
            })
            .finally(() => {
                console.log('done.');
                this.handleClose();
            })
        }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}