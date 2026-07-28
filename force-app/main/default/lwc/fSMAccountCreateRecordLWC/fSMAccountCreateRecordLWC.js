import { LightningElement, api, track } from 'lwc';
import changeFSMAccountValue from '@salesforce/apex/FSMAccountHandler.changeFSMAccountValue';
export default class fSMAccountCreateRecordLWC extends LightningElement {
    @api recordId;
    @track data;
    @track result;
    @track error;
connectedCallback(){
        // created a JSON representation of the Contact record, 
        // same as we would do in Lightning Aura Components
        this.newAccountId=this.recordId;
        changeFSMAccountValue({accId:this.newAccountId})
            .then(result => {
                //this.error = result;
                this.data='https://'+result;
                window.open(this.data,'_parent');
                //console.log(result);
            })
            .catch(error => {
                //console.log(error);
                this.error=error.body.message;
            });
    }
}
