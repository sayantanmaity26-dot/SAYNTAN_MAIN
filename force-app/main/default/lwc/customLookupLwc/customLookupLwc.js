import { LightningElement, api,track } from 'lwc';

export default class CustomLookupLwc extends LightningElement {
    @api childObjectApiName = 'Order'; //Contact is the default value
    @api targetFieldApiName = 'Contact__c'; //AccountId is the default value
    @api fieldLabel = 'Name';
    @api disabled = false;
    @api value;
    @api required = false;
    @api helpTool='';
    @api toolRequired =false;
    @api lookupValue;
    /*
    *This will check whether help Text is reqauired or not
    */
    get helpToolRequired(){
        return (helpTool !== '') ? true : false;
    }
    /*
    *This will called whenever a lookup value is selected in UI
    */
    handleChange(event) {
        console.log('lookup Val'+this.lookupValue);
        // Creates the event
        const selectedEvent = new CustomEvent('valueselected', {
            detail: event.detail.value
        });
        //dispatching the custom event
        this.dispatchEvent(selectedEvent);
    }
}
