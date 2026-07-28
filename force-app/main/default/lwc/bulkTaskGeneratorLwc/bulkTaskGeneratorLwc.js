import { LightningElement, api, wire, track } from 'lwc';
import getDataColumns from '@salesforce/apex/NCP_MassLoadController.getDataColumns';
import getResults from '@salesforce/apex/NCP_MassLoadController.getRecords';
import getVenueResults from '@salesforce/apex/NCP_MassLoadController.getVenueResults';
import getRowCount from '@salesforce/apex/NCP_MassLoadController.getNumRecordsForObject';
import getRowCountToggle from '@salesforce/apex/NCP_MassLoadController.getNumRecordsForObjectToggle';
import getAccountName from '@salesforce/apex/NCP_MassLoadController.getAccountName';
import addTaskRecords from '@salesforce/apex/NCP_MassLoadController.addTaskRecords';
import getLabel from '@salesforce/apex/NCP_MassLoadController.getChildObjectLabel';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import TaskSubtype_FIELD from '@salesforce/schema/Task.Task_Subtype__c';
import QP_FIELD from '@salesforce/schema/Task.Quoted_Price__c';
import WORKORDER_FIELD from '@salesforce/schema/Task.Work_Order_Required__c';
import Status_FIELD from '@salesforce/schema/Task.Status';
import Subject_FIELD  from '@salesforce/schema/Task.Subject';
import ActivityDate_FIELD from '@salesforce/schema/Task.ActivityDate';
import WhatId_FIELD from '@salesforce/schema/Task.WhatId';
import Priority_FIELD from '@salesforce/schema/Task.Priority';
import Description_FIELD from '@salesforce/schema/Task.Description';
import formFactorPropertyName from '@salesforce/client/formFactor';
import mobileErrorMsg from '@salesforce/label/c.Error_Msg_on_Mobile_App_For_New_Task';

export default class BulkTaskGeneratorLwc extends LightningElement {
    /*
    *all Variables Declaration
    */
    @api recordId;
    @api columnApiNames; //set in design phase in lightning page builder. dictates which columns will show in the data table
    @api childObjectApiName; //set in design phase in lightning page builder. dictates which object records are shown.
    @api lookupFieldApiName; //set in design phase in lightning page builder. Lookup field API Name on the related object.
    @api bShowDebugInfo; //set in design phase in lightning page builder. dictates whether to show debug information or not.
    @api selectRecordsButtonLabel; // set in design phase in lightning page builder. label of the button which launces the modal window showing the records to delete.
    @api orderByField; // set in design phase in lightning page builder. field to order the results by. default is Id
    @track totalNumberOfRows; // total number of records for the object defined by childObjectApiName
    @track accountName;
    resultsCount = 50; // number of rows to show at a time. essentially this is the 'page size'
    offsetCounter = 0; // used to calclulate the next set of records to show to the user. essentially the next page of results.
    @track fetchedData = []; // used to hold records to be displayed to the user
    loadMoreOffset = 25; // determines when to trigger infinite loading based on how many pixels the table's scroll position is from the bottom of the table.
    bShowLoadingSpinner = false; // visual indicaor to the user to tell them we're loading more data
    bEnableInfiniteLoading = false; // controls whether the user can keep scrolling to see all the records.
    selectedRows; //maintain a list of rows the user selected to take action on.
    @track previousSelctedRows = []; // when a user pages down, the system will lose previous selections. Use this to store them for later use.
    wiredDataFetch; // used in refreshApex call to refresh the cache after record delete
    wiredRowCount; // used in refreshApex call to refresh the cached value to reflect any deletion.
    @track modalHeader; // header of the modal window.
    @track bUserHasDeletePermission; // flag to indicate whether the user has delete permisisons on the child object.
    @track berror = false;
    @track berrorMsg;
    @track showTable = true;
    @track showTask = false;
    @track subType;
    selectedRecordId;
    @api currentVenueId;
    @track bWhoId;
    @track bRelAcc;
    @track bVenSel;
    @track txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    @track iconFlag = false;
    @track clearIconFlag = false;
    @track isLoading = true;
    @track status;
    @track workOrder;
    @track subject;
    @track dueDate;
    @track quotePrice;
    @track priority = 'Low';
    @track comments;
    @track toggleWindow;//Will show No records Error Message if records are not found else shows the Table content
    @track showMobileAppError = false;

/**Check the Form Factor and hide the Table for Mobile App */
    connectedCallback(){
        if(formFactorPropertyName !== 'Large')
        {
            this.showTable = false;
            this.showMobileAppError = true;
            this.berror = true;
            this.berrorMsg = mobileErrorMsg;
        }
    }
/**
*The following are the event handlers that stores the values from the Task Page
***/
    subTypeValue(event){
        this.subType = event.detail.value;
    }
    statusValue(event){
        this.status = event.detail.value;
    }

    workOrderValue(event){
        this.workOrder = event.detail.value;
    }
    subjectValue(event){
        this.subject = event.detail.value;
    }
    dueDateValue(event){
        this.dueDate = event.detail.value;
    }
    quotePriceValue(event){
        this.quotePrice = event.detail.value;
    }
    priorityValue(event){
        this.priority = event.detail.value;
    }
    commentsValue(event){
        this.comments = event.detail.value;
    }
/*
    Nullify the input Values in the Task Form
**/
    clearValues(){
      this.comments          =   '';
      this.dueDate           =   '';
      this.priority          =   'Low';
      this.quotePrice        =   '';
      this.subType           =   '';
      this.status            =   '';
      this.bWhoId            =   null;
      this.bRelAcc           =   null;
      this.subject           =   '';
      this.selectRecordName  =   '';
      this.currentVenueId    =   null;
      this.iconFlag          =   true;
      this.clearIconFlag     =   false;
      this.inputReadOnly     =   false;
      this.bVenSel           =   null;
      this.workOrder ='';
  }
/*
*This Method checks the required fields are filled or not
*/
   checkValidity(){
    var dSubj = this.template.querySelector("[data-api='dSubj']").value;
    var dDate= this.template.querySelector("[data-api='dDate']").value;
    var dSubType = this.template.querySelector("[data-api='dSubType']").value;
    var dstatus= this.template.querySelector("[data-api='dStatus']").value;
    var dWorkOrder= this.template.querySelector("[data-api='dWorkOrder']").value;

    if(dSubj === '' || dDate === '' || (dSubType === undefined || dstatus ===undefined || dWorkOrder ===undefined)){
        this.berrorMsg = 'These required fields must be completed: Task Subtype, Status, Subject, Due Date, Work Order Required?';
        this.berror = true;
            this.isLoading = false;
            return false;
        }else{
            this.berror = false;
            return true;
        }
    }
/*
*Picklist values for Task Sub Types
*/
   get options() {
    return [
        { label: 'Lost', value: 'Retire' },
        { label: 'Sell in Place', value: 'Sell in Place' },
        { label: 'Transfer', value: 'Transfer' },
    ];
    }
/*
*Picklist values for Task Priority
*/
get priorities(){
    return [
        { label: 'High', value: 'High' },
        { label: 'Medium', value: 'Medium' },
        { label: 'Low', value: 'Low' },
    ];
   }
/*
*Picklist values for Task Status
*/
   get statusOpts() {
    return [
        { label: 'Open', value: 'Open' },
        { label: 'In Progress', value: 'In Progress' },
        { label: 'Completed', value: 'Completed' },
        { label: 'Cancelled', value: 'Cancelled' }
    ];
    }

    get workOrderOpts() {
        return [
            { label: 'Yes - Send Work Order to Service Provider', value: 'Yes - Send Work Order to Service Provider' },
            { label: 'No - System Transfer only', value: 'No - System Transfer only' }
           
        ];
        }
/**
 *This Function stores the whoId
 */
    handleContactSelcted(event)
    {
        this.bWhoId = ( event.detail && (event.detail.length > 0) ) ? event.detail[0] : null;
    }
/**
 *This Function stores the Related Account Id
 */
    handleAccSelcted(event)
    {
        this.bRelAcc = ( event.detail && (event.detail.length > 0) ) ? event.detail[0] : null;
    }
/**
 *This Function called when a Venue is selected
 */
    setSelectedRecord(event) {
        this.currentVenueId = event.currentTarget.dataset.id;
        this.bVenSel = event.currentTarget.dataset.id;
        console.log('this current Venue Id'+  this.currentVenueId);
        console.log('this bVenSel Id'+  this.bVenSel);
        this.txtclassname =  'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        this.iconFlag = false;
        this.clearIconFlag = true;
        this.selectRecordName = event.currentTarget.dataset.name;
        var selectName = event.currentTarget.dataset.name;
        this.selectRecordId = this.currentVenueId;
        this.inputReadOnly = true;
        const selectedEvent = new CustomEvent('selected', { detail: {selectName}, });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }
/**
 *This Function will resets the Venue Lookup Value
 */
    resetData() {
        this.selectRecordName = '';
        this.selectRecordId = '';
        this.bVenSel = null;
        console.log('this bVenSel Id'+  this.bVenSel);
        this.inputReadOnly = false;
        this.iconFlag = true;
        this.clearIconFlag = false;
    }
/*
*when Save button is clicked, the task will be get saved
*/
saveFinal() {
    this.isLoading = true;
    const fields = {};
    fields[TaskSubtype_FIELD.fieldApiName] = this.template.querySelector("[data-api='dSubType']").value;
    fields[Status_FIELD.fieldApiName] = this.template.querySelector("[data-api='dStatus']").value;
    fields[Subject_FIELD.fieldApiName] = this.template.querySelector("[data-api='dSubj']").value;
    fields[ActivityDate_FIELD.fieldApiName] = this.template.querySelector("[data-api='dDate']").value;
    fields[WhatId_FIELD.fieldApiName] = this.template.querySelector("[data-api='dWhatId']").value;
    fields[Priority_FIELD.fieldApiName] = this.template.querySelector("[data-api='dPriorities']").value;
    fields[Description_FIELD.fieldApiName] = this.template.querySelector("[data-api='dComments']").value;
    fields[QP_FIELD.fieldApiName] = this.template.querySelector("[data-api='dQuote']").value;
    fields[WORKORDER_FIELD.fieldApiName] = this.template.querySelector("[data-api='dWorkOrder']").value;
    let idList = [];
    for(const entry in this.selectedRows) {
        if(this.selectedRows[entry].Id){
            idList.push(this.selectedRows[entry].Id);
        }
    }
    const keyString =  JSON.stringify(fields);
       var bcheck= this.checkValidity();
     if(bcheck === true)
        {
            addTaskRecords( {idsToAddList: idList, objId: this.recordId , taskBuffer: keyString , whoIdApex: this.bWhoId, relAccId: this.bRelAcc, relVenId: this.bVenSel } )
                .then( data => {
                    if(data) {
                        this.closeModal();
                        const evt = new ShowToastEvent({
                            title: 'Success!',
                            message: data===1 ? data+' Task was created' : data+' Tasks were created',
                            variant: 'success'
                        });
                        this.isLoading = false;
                        this.dispatchEvent(evt);
                        this.dispatchEvent( new CustomEvent('quit') );
                        this.clearValues();
                        this.selectedRows = [];
                        this.previousSelctedRows = [];
                        this.showTable = true;
                        this.showTask  = false;
                        refreshApex(this.toggleWindow);
                        refreshApex(this.wiredRowCount); // now that data has been Added, udpate the total number of rows.
                        return refreshApex(this.wiredDataFetch); // now that data has been Added, update the records data set to remove the Added Assets from cache.
                    }
                }).catch(error => {
                    this.isLoading = false;
                    this.berrorMsg= error.body.message;
                    this.berror=true;
                    console.log('ERROR FETCHING DATA: ' + JSON.stringify(error)); });
        }
     }
/**
 *Custom Look Up Serach for Venue Field
*/
searchField(event) {
    var currentText = event.target.value;
    this.LoadingText = true;
    getVenueResults({ ObjectName: 'Venue__c', fieldName: 'Name', value: currentText, accId:this.bRelAcc })
    .then(result => {
        this.searchRecords= result;
        this.LoadingText = false;
        this.txtclassname =  result.length > 0 ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open' : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        if(currentText.length > 0 && result.length === 0) {
            this.messageFlag = true;
        }
        else {
            this.messageFlag = false;
        }
        if(this.selectRecordId != null && this.selectRecordId.length > 0) {
            this.iconFlag = false;
            this.clearIconFlag = true;
        }
        else {
            this.iconFlag = true;
            this.clearIconFlag = false;
        }
    })
    .catch(error => {
        console.log(error);
    });
}
/*
*To get the data columns from Apex class
**/
    @wire (getDataColumns, {apiNames: '$columnApiNames', obj: '$childObjectApiName'})
    columns;

/*
*To get the Label Name from Apex class
**/
    @wire(getLabel, {objApiName: '$childObjectApiName'})
    childObjectLabel;
/*
*To get the Row Count from Apex class
**/
    @wire (getRowCount, {obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId' })
    rowCount(value) {
        this.wiredRowCount = value;
        if(value.data) {
            this.showTable= true;
            this.totalNumberOfRows = value.data;
            this.showTable = true;
        }
        else if(value.error) {
            console.log('error getting row count for object');
            console.log('ERROR::: ' + JSON.stringify(value.error.body));
        }
    }
/*
*To get the Row Count from Apex class to show the error Message or Table Window
**/
@wire (getRowCountToggle, {obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId' })
rowCountToggle(value){
    this.toggleWindow = value;
    if(value.data === true){
      this.isLoading = false;
    }else{
      this.isLoading = false;
    }
}
/**
 * To Fetch Account Name
 */
    @wire (getAccountName, {parentRecordId: '$recordId' })
    accNameFind(value) {
        this.wiredRowCount = value;
        if(value.data) {
            this.accountName = value.data;
            this.modalHeader = 'Select Trade Assets: '+ this.accountName;
        }
        else if(value.error) {
            console.log('error getting row count for object');
            console.log('ERROR::: ' + JSON.stringify(value.error.body));
        }
    }
/**
 * To get The Results Count from Apex class
 */
    @wire (getResults, { fields: '$columnApiNames', obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId', rowsReturned: '$resultsCount', offsetBy: 0, orderByField: '$orderByField' })
    initialDataFetch(value){
        this.wiredDataFetch = value; //hold on to the previous value to refresh
        this.fetchedData = value.data;
        if(this.fetchedData) {
            this.offsetCounter++;
            this.bEnableInfiniteLoading = true;
        }
    }
/**
* @function dataColumns
* @description used to pretty print JSON for <span style='color:red;'>debugging</span> purposes.
* @returns {String} A string representation of JSON object.
* @todo REMOVE FOR PRODUCTION
*/
    get dataColumns() {
        return JSON.stringify(this.columns, null, 2);
    }

/**
* @function showSelectedRecords
* @description used to pretty print JSON for <span style='color:red;'>debugging</span> purposes.
* @returns {String} A string representation of JSON object.
* @todo REMOVE FOR PRODUCTION
*/
    get showSelectedRecords() {
        return JSON.stringify(this.selectedRows, null, 2);
    }
    get loadMoreStatus() {
        if(!this.totalNumberOfRows) {
            return `Showing first ${this.fetchedData.length} records. Scroll to the end of the table to load more and see total record count.`;
        } else {
            return`Showing ${this.fetchedData.length} of ${this.totalNumberOfRows} records`;
        }
    }
    get selectedRowsCount() {
        return this.selectedRows ? this.selectedRows.length : 0;
    }
    get noRowsSelected(){
        if(this.selectedRows){
            return (this.selectedRows.length === 0) ? true : false;
        }else{
            return true;
        }
    }
/**
 * Loads more data when the user scrolls past the bottom of the table displayed.
 * @param {Object} event - event object passed from the user clicking on the delete button
 */
    loadMoreData(event) {
        event.preventDefault();
        //Display a spinner to signal that data is being loaded
        this.bShowLoadingSpinner = true;
        //get the next page of results to show the user. we pass to the apex method the list of field api names,
        //object api name, how many results to return (page size), and how to calulate where to get the next page of results from in the full list of records for the obejct.
        getResults({ fields: this.columnApiNames, obj: this.childObjectApiName, lookupField: this.lookupFieldApiName, parentRecordId: this.recordId, rowsReturned: this.resultsCount, offsetBy: this.offsetCounter * 50, orderByField: this.orderByField })
            .then(data => {
                if (this.fetchedData.length >= this.totalNumberOfRows) {
                    this.bEnableInfiniteLoading = false;
                } else {
                    const _currentData = this.fetchedData;
                    const newData = _currentData.concat(data); //Appends new data to the end of the table so that the user can see all the data fetched so far
                    this.fetchedData = newData;
                    this.offsetCounter++;
                }
                this.bShowLoadingSpinner = false; // hide the spinner sinc we have data now.
            }).catch(error => { console.log('ERROR FETCHING DATA: ' + JSON.stringify(error)); });
    }
/**
 * Stores the list of records the user selected to take action on.
 * @param {Object} event - event object passed when the user selects a row
 */
    setSelectedRows(event) {
        this.selectedRows = event.detail.selectedRows;
        this.previousSelctedRows = this.selectedRows.map(({ Id }) => Id);
    }
/*
Next Screen
*/
nextScreen(){
    this.isLoading = true;
    this.previousSelctedRows = this.selectedRows.map(({ Id }) => Id);
    this.showTable = false;
    this.showTask = true;
    this.isLoading = false;
}
/*
Previous Screen
*/
previousScreen(){
    this.isLoading = true;
    this.showTask = false;
    this.berror=false;
    this.berrorMsg='';
    this.showTable = true;
    this.isLoading = false;
}
/**
 * Reset the data table. This is primarily used when rows have been Added. We want to show the updated informatoin
 * to the user, meaning Added rows should not show up again. We reset the table during Add operation and call refreshApex
 * so that provisioned data is updated from a query instead of from cache.
 */
resetDataTable() {
        this.berror= false;
        this.previousSelctedRows = [];
        this.selectedRows = [];
        this.offsetCounter = 0;
        this.bShowLoadingSpinner = false;
        this.bEnableInfiniteLoading = false;
    }
/**
 * Refreshes the Table Contents.
 */
refreshTable(evt) {
    const buttonIcon = evt.target.querySelector('.slds-button__icon');
    buttonIcon.classList.add('refreshRotate');
    this.showTable= false;
    this.resetDataTable();
    refreshApex(this.toggleWindow);
    refreshApex(this.wiredRowCount);
    return refreshApex(this.wiredDataFetch)
    .then(() => {
        buttonIcon.classList.remove('refreshRotate');
        this.showTable= true;
    });
}
/**
 * This Function will close the Modal Window.
 */
closeModal() {
    this.clearValues();
    this.showTable = true;
    this.showTask  = false;
    this.resetDataTable();
    refreshApex(this.toggleWindow);
    refreshApex(this.wiredRowCount); // now that data has been Added, udpate the total number of rows.
    refreshApex(this.wiredDataFetch);
    this.dispatchEvent( new CustomEvent('quit') );
}
/**
 * This Function will renders the post component is got load.
 * Check the Form Factor and hide the Table for Mobile App
 */
renderedCallback()
{
    if(formFactorPropertyName !== 'Large'){
        this.showTable = false;
        this.showMobileAppError = true;
        this.berror = true;
        this.berrorMsg = mobileErrorMsg;
     }
    return refreshApex(this.toggleWindow);
}
}