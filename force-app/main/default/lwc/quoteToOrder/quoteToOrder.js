import { LightningElement, wire, api, track } from 'lwc';
import convertQuote from '@salesforce/apex/ConvertQuoteToOrder.convertQuote';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class quoteToOrder extends NavigationMixin(LightningElement) {
    @api recordId;
    @api objectApiName = 'Quote';
    @track cloneMessage;
    @track url;
    @track daOrder;
    // fires on initiation of component.
    connectedCallback() {
        // call to Apex class to perform quote to order creation
        convertQuote({quoteId: this.recordId }).then(result => {
            this.daOrder = result;
            this.showToast('Success', 'Your Order has been successfully created!', 'success');
            /* Commneted for NCPSL-15837
            if(this.daOrder.startsWith('801'))
                this.showToast('Success', 'Your Order has been successfully created!', 'success');
            else if(this.daOrder.includes("NoOrder")){
                this.showToast('Error','All items on this Quote can not be added to an Order as they are no longer Orderable','error');
                this.daOrder=this.daOrder.split("_")[0];
            }
            else
                this.showToast('Success','The Quote is converted into multiple Orders. Please navigate to the Orders related list on the respective Account.', 'success');
            */    
          this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.daOrder,
                    objectApiName: 'Order', 
                    actionName: 'view'
                }
            }); 
        })
            .catch(error => {
              this.cloneMessage = 'There was an error converting the Quote: ' + error.body.message;
            });
    }
    showToast(theTitle, theMessage, theVariant) {
        const event = new ShowToastEvent({
            title: theTitle,
            message: theMessage,
            variant: theVariant
        });
        this.dispatchEvent(event);
    } 
}