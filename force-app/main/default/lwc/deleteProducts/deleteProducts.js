import { LightningElement, wire,api, track } from 'lwc';
import fetchQLIRecord from '@salesforce/apex/DeleteProductsApex.fetchQLIRecord';
import deleteMultipleQLIRecord from '@salesforce/apex/DeleteProductsApex.deleteMultipleQLIRecord';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

const COLS = [
    { label: 'Product', fieldName: 'recordLink', type:'url', typeAttributes: { label: { fieldName: 'prodName' }, tooltip:'Go to detail page', target: '_blank' }},
    { label: 'Product SKU', fieldName: 'SKU__c',type:'text'},
    { label: 'Equipment Type', fieldName: 'Equipment_Type_UI__c',type:'text'}, // Added for NCPSL-16215
    { label: 'Type', fieldName: 'Type__c', type:'text'},
    { label: 'Sell Unit of Measure', fieldName: 'Sell_Unit_of_Measure__c', type:'text'},
    { label: 'Quantity', fieldName: 'Quantity', type:'text'}, 
    { label: 'SAP - Sales Price', fieldName: 'UnitPrice', type:'currency'}, 
    { label: 'Comped?', fieldName: 'Comped__c', type:'boolean'}, 
    { label: 'Ownership Status', fieldName: 'Ownership_Status__c', type:'text'} 

]; 

export default class LwdDeleteMultipleRecord extends NavigationMixin(LightningElement) {  
cols = COLS; 
selectedRows = []; 
error;
selectRows = 0;
@api recordId;
@api selectedQliIdList=[];   
@track qliList = [];
@track wiredQliList = [];
@track isModalOpen = false;
@track errorMsg;
quoteStatus; // NCPSL-24525

@wire(fetchQLIRecord,{quoteId:'$recordId'})
getQliList(result) { 
    this.wiredQliList = result;
    console.log('result',result);    
    this.selectedRows=[];
    this.qliList = [];
    if (result.data) {  
        var tempQliList = [];  
        for (var i = 0; i < result.data.length; i++) {  
            let tempRecord = Object.assign({snb:'abc'}, result.data[i]); //cloning object  
            tempRecord.recordLink = "/" + tempRecord.Id; 
            tempRecord.prodName = tempRecord.Product2.Name;
            tempQliList.push(tempRecord);
        }
        this.qliList = tempQliList;  
        this.error = undefined;
        
        //  ADDED for NCPSL-24525 — No QLI validation start
            if (this.qliList.length === 0) { 
                this.dispatchEvent( 
                    new ShowToastEvent({ 
                        title: 'Info', 
                        message: 'There are no products available to delete.', 
                        variant: 'info' 
                    }) 
                ); 
            }
        // NCPSL-24525 end
    } 
    else if (result.error) {  
        this.error = result.error;  
        console.log('error',this.error);
        this.qliList = undefined;  
    }  
}


handleSelect( event ) {
    const selRows = event.detail.selectedRows;
    console.log( 'Selected Rows are ' + JSON.stringify ( selRows ) );
    if ( this.selectedRows.length < selRows.length ) {
        console.log( 'Selected' );
    } 
    else {
        console.log( 'Deselected' );
        let deselectedRecs = this.selectedRows
        .filter(x => !selRows.includes(x))
        .concat(selRows.filter(x => !this.selectedRows.includes(x)));
        console.log( 'Deselected Recs are ' + JSON.stringify( deselectedRecs ) );
    }
    this.selectedRows = selRows;
}


get selectedRowsForDelete() {
    return `${this.selectedRows.length}`;
}


deleteQliRowAction(){
    this.selectedQliIdList=[];
    for (let i = 0; i<this.selectedRows.length; i++){
        this.selectedQliIdList.push(this.selectedRows[i].Id);
    }
    deleteMultipleQLIRecord({qliObj:this.selectedQliIdList})
    .then(()=>{
        this.template.querySelector('lightning-datatable').selectedQliRows=[];
        const toastEvent = new ShowToastEvent({
            title:'Success!',
            message:'Records deleted successfully',
            variant:'success'
        });
        this.dispatchEvent(toastEvent);
        this.isModalOpen = false;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordRelationshipPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'QuoteLineItem',
                relationshipApiName: 'QuoteLineItems',
                actionName: 'view'
            },
        });
        setTimeout(function () {
            location.reload();
        }, 1000);
    
        
    })
    .catch(error =>{
        this.errorMsg =error;
        //window.console.log('unable to delete the record due to ' + JSON.stringify(this.errorMsg));
        
        //  ADDED for NCPSL-24525 — Show validation to user
        this.dispatchEvent(
        new ShowToastEvent({
            title: 'Error',
            message: error?.body?.message || 'Delete Products failed.',
            variant: 'error'
        })
        );

        // failure

    });
}

handleCancel(){
    this[NavigationMixin.Navigate]({
        type: 'standard__recordRelationshipPage',
        attributes: {
            recordId: this.recordId,
            objectApiName: 'QuoteLineItem',
            relationshipApiName: 'QuoteLineItems',
            actionName: 'view'
        },
    })
}

 //Boolean tracked variable to indicate if modal is open or not default value is false as modal is closed when page is loaded 
@track isModalOpen = false;

    openModal() {
        //  ADDED for NCPSL-24525 — No QLI validation start
        if (this.qliList.length === 0) { 
            this.dispatchEvent( 
                new ShowToastEvent({ 
                    title:'Error!', 
                    message:'Please select at least one product to delete.', 
                    variant:'error' 
                }) 
            ); 
            return; 
        }
        // NCPSL-24525 end
        // to open modal set isModalOpen tarck value as true
        if(this.selectedRows.length > 0){
            this.isModalOpen = true;
        } 
        else {
            const evt = new ShowToastEvent({
                title:'Error!',
                message:'Please select at least one product to delete.',
                variant:'error'
            });
            this.dispatchEvent(evt);
        }
    }
    
    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
    }

}