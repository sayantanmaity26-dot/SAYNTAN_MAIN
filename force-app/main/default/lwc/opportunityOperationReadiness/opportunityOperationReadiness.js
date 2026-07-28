import {  LightningElement,api,wire } from 'lwc';

export default class OpportunityOperationReadiness extends LightningElement {

    @api oppId='';
    @api accId='';
    notDisplay= false;
    lookupOpportunityRecord(event){
        if(event.detail.selectedRecord != null){
        this.oppId = event.detail.selectedRecord.Id;
        this.notDisplay = true;
        this.handleRefreshOpportunity();
        }else{
            this.oppId= null;
            this.notDisplay = false;
            this.handleRefreshOpportunity();
        }
        console.log(this.oppId);
    }
    lookupRecord(event){
        if(event.detail.selectedRecord != null){
            this.accId = event.detail.selectedRecord.Id;
            
            }else{
                this.accId= '';
                this.oppId= '';
                this.notDisplay = false;
                this.handleOpportunityRemoval();
            }
            console.log(this.accId);
        //alert('Selected Record Value on Parent Component is ' +  JSON.stringify(event.detail.selectedRecord));
    }
    handleOpportunityRemoval(){
        this.template.querySelectorAll("c-custom-look-up-value")
      .forEach(element => {element.removeOpportunityValue();});
    }
    handleRefreshOpportunity(){
        this.template.querySelectorAll("c-site-readiness-section")
      .forEach(element => {element.removeOpportunityRefresh();});
    }
}