/**
    *    @author :  Cognizant Technology solutions  
    *    @description : Created this lwc As part of EDR button and logic handle created for ISAR As part of NCPSL-23451
    * @lastmodified : 07/13/2025
*/
import { LightningElement, api } from 'lwc';
import { FlowAttributeChangeEvent, FlowNavigationNextEvent,FlowNavigationBackEvent } from 'lightning/flowSupport';
 
export default class FlowActionButtons extends LightningElement {
    @api buttonClicked;
 
    handlePrevious() {
        this.dispatchEvent(new FlowNavigationBackEvent());
    }
    /*handleSave() {
        this.buttonClicked = 'Save';
        this.dispatchEvent(new FlowAttributeChangeEvent('buttonClicked', this.buttonClicked));
        this.dispatchEvent(new FlowNavigationNextEvent());
    }*/
 
    handleSubmit() {
        this.buttonClicked = 'Submit';
        this.dispatchEvent(new FlowAttributeChangeEvent('buttonClicked', this.buttonClicked));
        this.dispatchEvent(new FlowNavigationNextEvent());
    }
 
    handleCancel() {
        this.buttonClicked = 'Cancel';
        this.dispatchEvent(new FlowAttributeChangeEvent('buttonClicked', this.buttonClicked));
        this.dispatchEvent(new FlowNavigationNextEvent());
    }
}