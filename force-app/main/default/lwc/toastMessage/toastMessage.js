import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowNavigationFinishEvent,FlowNavigationNextEvent,FlowNavigationPauseEvent } from 'lightning/flowSupport';


export default class ToastMessage extends LightningElement {
    @api mode;
    @api variant;
    @api message;
    @api title
    connectedCallback() {
        this.handleShowToast();
        this.handleNext();
        this.handoverCloseAction();
    }
    handleShowToast() {
        const toastEvt = new ShowToastEvent({
            title: this.title,
            mode: this.mode,
            variant: this.variant,
            message: this.message
        });
        this.dispatchEvent(toastEvt);
    }
    handleNext(){
        const navigateNextEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(navigateNextEvent);
        
    }
    handoverCloseAction() {
        const navigateNextEvent = new FlowNavigationFinishEvent();
        this.dispatchEvent(navigateNextEvent);
    }
}