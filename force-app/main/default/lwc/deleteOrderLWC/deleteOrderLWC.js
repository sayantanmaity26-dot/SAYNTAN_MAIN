// import uiRecordApi to delete record
import { LightningElement, api, track } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from 'lightning/navigation';
import QUOTE_OBJECT_Opportunity_Field from "@salesforce/schema/Quote.OpportunityId";
import deleteDraftOrders from "@salesforce/apex/OrderServicesWoutSharing.deleteDraftOrders";
export default class deleteQuoteLWC extends NavigationMixin(LightningElement) 
{
        accRecord;
        @track itisdelete=false;
        @api recordId;
        @api objectApiName;
        @api oppRecId;    
        @track error;
        @track  managingMember=null;
        @track  errorMsg        = "";
        @track  hasError        = false;
        @track  modalTitle      = "";
        @track  showModal1       = false;
        @track statusError=false;
        @track roleError=false;
                
           connectedCallback() {
                this.itisdelete = true;
             } 
                      
    handleDelete() {  
        deleteDraftOrders({oldOrd:this.recordId})
        .then( res => {
            if ( res ) {
                
                if(res==='statusError'){
                  this.statusError=true; 
                }else if(res==='roleError'){
                    this.roleError=true; 
                    this.itisdelete=false;                  
                }
                this.errorMsg = res;
                this.hasError = true;
            } else{
                this.hasError = false;                
                this.toast( "Order was deleted successfully.", null, "dismissable", "success", );
                this.closeQuickAction();
                //this.refreshQuick();
                this.navigateToOrderListView();                            
            }
        } )
        .catch( err => {
            console.error(err);
        } );
    }
         
    openmodel() {
        this.itisdelete = true;
    }

    closeModal() {
        //this.itisdelete=false;
        this.closeQuickAction();
    }
    closeQuickAction() {
        const closeQA = new CustomEvent('close');
        this.dispatchEvent(closeQA);
    }
    navigateToOrderListView() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Order',
                actionName: 'list'
            },
            state: {
                filterName: 'Recent'
            },
        });
    }
    
    refreshQuick(){        
        const refreshord= new CustomEvent('refresh');
        this.dispatchEvent(refreshord);
    }
     
        toast(aTitle, aMessage, aMode, aVariant) {
            this.dispatchEvent( new ShowToastEvent( {
                title   : aTitle,
                message : aMessage,
                mode    : aMode,
                variant : aVariant,
            } ) );
        }        
        
    }