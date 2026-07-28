/**
    *    @author :  Cognizant Technology solutions  
    *    @description : Created this lwc As part of EDR Toast message created As part of NCPSL-23511 and this component can be resued in a screen flow if a toast is needed
    * @lastmodified : 07/13/2025
*/
import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowNavigationFinishEvent } from 'lightning/flowSupport';

export default class EditToast extends LightningElement {
    @api message;
    @api mode = 'dismissible';
    @api title;
    @api variant;

    connectedCallback() {
        if (!this.message) return;

        setTimeout(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.title,
                    message: this.message,
                    variant: this.variant,
                    mode: this.mode
                })
            );

            setTimeout(() => {
                this.dispatchEvent(new FlowNavigationFinishEvent());
            }, 300);
        }, 100);
    }
}