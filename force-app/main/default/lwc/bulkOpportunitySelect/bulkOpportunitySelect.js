/* eslint-disable vars-on-top */
import { LightningElement, wire, api, track } from 'lwc';
import initRecords from '@salesforce/apex/LWCDataTableController.initRecords';
import getsObjectDetails from '@salesforce/apex/LWCDataTableController.getsObjectDetails';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import processCloneQuote from '@salesforce/apex/ProcessBulkQuoteClone.processCloneQuote';


export default class BulkOpportunitySelect extends NavigationMixin(LightningElement) {
    searchKey = '';
    @api filter = '';
    @api isSearchChangeExecuted = false;
    @api currentpage;
    @api objectApiName = 'Opportunity';
    @api fieldNamesStr = 'Account_Name_Apex__c,SAP_ID_Apex__c,Opportunity_Name_Apex__c,Owner_Alias_Apex__c';
    @api inlineEdit = false;
    @api colAction = false;
    wiredsObjectData;
    @track data;
    @track columns;
    @api totalNumberOfRows;
    @api recordIds;
    @api tfilter;
    @api accountIds;
    @api quoteIds;
    @api opportunityIds;
    @api newopportunityIds;
    @api newAccountIds;
    @api globalAccountIds;
    @api entityId;
    @api quoteId;
    @api repAccounts;
    @api repAccId;
    @api value= '';
    @track selectedOption;
    @api repNames;
    @api repName;
    @api objectApiNameNew='Account';
	@track wiredsObjectDataNew;
    @track columnsNew;
	@api selected;
    @api fieldNamesStrNew='Name,NCP_Representative_Account__c';
    @track dySobject= [];
    //@wire(processClone, { accountIds:'$newAccountIds', orderId:'$entityId' })


    //@wire (setAccountList) tfilter;
    @wire(CurrentPageReference) pageRef;
    //@wire (setAccountList) accountIds;
    // @wire(processClone, { accountIds: '$newAccountIds', orderId: '$entityId' }) accounts;
    @wire(initRecords, { ObjectName: '$objectApiName', fieldNamesStr: '$fieldNamesStr', recordId: '', Orderby: 'Id', OrderDir: 'ASC', inlineEdit: '$inlineEdit', enableColAction: '$colAction', filter: '$filter' })
    wiredSobjects(result) {
        console.log('result in search @init: ', result);
        this.wiredsObjectData = result;
        if (result.data) {
            this.data = result.data.sobList;
            this.columns = result.data.ldwList;
            console.log('data in @wire ', this.data);
            this.totalNumberOfRows = result.data.totalCount;

        }
    }
    @wire(getsObjectDetails, { objName: 'Account' })
    wiredResult(result) {
        if (result.data) {
            //mapData = [];
            var conts = result.data;
            // eslint-disable-next-line guard-for-in
            // eslint-disable-next-line guard-for-in
            for(var key in conts){
                this.dySobject.push({value:conts[key], key:key}); //Here we are creating the array to show on UI.
            }
        }
    }
    onValueSelection(event){
        // eslint-disable-next-line no-alert
        const fieldn = event.target.name;
        if (fieldn === 'optionSelect') {
        this.selected=event.target.value;
       }
    }
    handleKeyChange(event) {
        if (this.searchKey !== event.target.value) {
            this.isSearchChangeExecuted = false;
            this.searchKey = event.target.value;
            this.currentpage = 1;
        }
        console.log('In handleKeyChange ', this.searchKey);
        this.filter = this.searchKey;   // may change it later to include other criteria
    }

    getSelectedName(event) {
        console.log('in getSelectedName');
        var selectedRows = event.detail.selectedRows;
        var recordIds = [];
        var i = 0;
        if (selectedRows.length > 0) {
            for (i = 0; i < selectedRows.length; i++) {
                recordIds.push(selectedRows[i].Id);
                // globalRecordIds.push(selectedRows[i].Id);
            }
            console.log('before selected event');
            const selectedEvent = new CustomEvent('selected', { detail: { recordIds }, });
            console.log('after selected event');
            // Dispatches the event.
            console.log('before dispatchEvent');
            this.dispatchEvent(selectedEvent);
            this.globalAccountIds = recordIds;
        }

        // fire contactSelected event
    }

    loadMoreData() {
        /*
            //Display a spinner to signal that data is being loaded
            //Display "Loading" when more data is being loaded
            //Process as needed
            //seems unused -jr
        */
    }
    cloneList() {
        console.log('*** in cloneList event');
        let test = this.template.querySelector('lightning-button');
        test.disabled = true;
        console.log('*** in cloneList event' + this.globalAccountIds);
        this.newopportunityIds = this.globalAccountIds;
        this.repAccounts = this.selectRecordId;
        this.repNames = this.selected;
        processCloneQuote({ opportunityIds: this.newopportunityIds,quoteId: this.entityId,repAccId:this.repAccounts,repName:this.repNames }).then( {
            //this.contacts = result;
        })
            .catch( {
                //this.error = error;
            });
     alert('Cloning Process Complete, please close popup window.');
    }
}