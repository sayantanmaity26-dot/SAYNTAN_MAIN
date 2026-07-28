import { LightningElement, api, wire, track } from 'lwc';
import getDataColumns from '@salesforce/apex/NCP_MassLoadController.getDataColumns';
import getResults from '@salesforce/apex/NCP_MassLoadController.getRecords';
import getRowCount from '@salesforce/apex/NCP_MassLoadController.getNumRecordsForObject';
import getRowCountToggle from '@salesforce/apex/NCP_MassLoadController.getNumRecordsForObjectToggle';
import getAccountName from '@salesforce/apex/NCP_MassLoadController.getAccountName';
import addSelectedRecords from '@salesforce/apex/NCP_MassLoadController.addSelectedRecords';
import getLabel from '@salesforce/apex/NCP_MassLoadController.getChildObjectLabel';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import formFactorPropertyName from '@salesforce/client/formFactor';
import mobileErrorMsg from '@salesforce/label/c.Error_Msg_on_Mobile_App_For_Add_Trade_Asset_Button';

export default class MassLoad extends LightningElement {
    @api recordId;
    @api columnApiNames; //set in design phase in lightning page builder. dictates which columns will show in the data table
    @api childObjectApiName; //set in design phase in lightning page builder. dictates which object records are shown.
    @api lookupFieldApiName; //set in design phase in lightning page builder. Lookup field API Name on the related object.
    @api bShowDebugInfo; //set in design phase in lightning page builder. dictates whether to show debug information or not.
    @api selectRecordsButtonLabel; // set in design phase in lightning page builder. label of the button which launces the modal window showing the records to delete.
    @api orderByField; // set in design phase in lightning page builder. field to order the results by. default is Id
    @track totalNumberOfRows; // total number of records for the object defined by childObjectApiName
    accountName;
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
    @track berror = false;
    @track berrorMsg;
    @track showTable = true;
    @track isLoading =false;
    @track toggleWindow;//Will show No records Error Message if records are not found else shows the Table content
    @track showMobileAppError = false;
 /*Check the Browser is invoked from Mobile App or Desktop */
    connectedCallback(){
        if(formFactorPropertyName !== 'Large'){
            this.showTable = false;
            this.showMobileAppError = true;
            this.berror = true;
            this.berrorMsg = mobileErrorMsg;
        }
    }

    /**
     * @function @wire
     * @description Call  <pre><code>@wire(getDataColumns, {apiNames: '$columnApiNames', obj: '$childObjectApiName'})</code></pre> to build a list of columns to display.
     */
    @wire (getDataColumns, {apiNames: '$columnApiNames', obj: '$childObjectApiName'})
    columns;

    /**
     * @function @wire
     * @description Call <pre><code>@wire(getLabel, {objApiName: '$childObjectApiName'})</code></pre> to get the label for the child object
     */
    @wire(getLabel, {objApiName: '$childObjectApiName'})
    childObjectLabel;

   /**
     * @function @wire
     * @description Call <pre><code>@wire(getRowCount, {obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId' })</code></pre> to get total number of records for the object defined by childObjectApiName
     */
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
// To Fetch Account Name
    @wire (getAccountName, {parentRecordId: '$recordId' })
    accNameFind(value) {
        this.wiredRowCount = value;
        if(value.data) {
            this.accountName = value.data;
            this.modalHeader = 'Add Trade Assets: '+ this.accountName;
        }
        else if(value.error) {
            console.log('error getting row count for object');
            console.log('ERROR::: ' + JSON.stringify(value.error.body));
        }
    }
    /**
     * @function @wire
     * @description Call <pre><code>@wire(getResults, { fields: '$columnApiNames', obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId', rowsReturned: '$resultsCount', offsetBy: 0, orderByField: '$orderByField' })</code></pre>
     */
    @wire (getResults, { fields: '$columnApiNames', obj: '$childObjectApiName', lookupField: '$lookupFieldApiName', parentRecordId: '$recordId', rowsReturned: '$resultsCount', offsetBy: 0, orderByField: '$orderByField' })
    initialDataFetch(value){
        this.wiredDataFetch = value; //hold on to the previous value to refresh
        this.fetchedData = value.data;
        this.isLoading = false;
        if(this.fetchedData) {
            this.offsetCounter++;
            this.bEnableInfiniteLoading = true;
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
    /**
    * To load More Records while scrolling down in Table, tis Function will be called*/
    get loadMoreStatus() {
        if(!this.totalNumberOfRows) {
            return `Showing first ${this.fetchedData.length} records. Scroll to the end of the table to load more and see total record count.`;
        } else {
            return`Showing ${this.fetchedData.length} of ${this.totalNumberOfRows} records`;
        }
    }
    /**
    * To get selected Row Count
    */
    get selectedRowsCount() {
        return this.selectedRows ? this.selectedRows.length : 0;
    }
    /**
     * Loads more data when the user scrolls past the bottom of the table displayed.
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
     if user pages down, the event.detail.selectedRows won't have previous selections,
     so store them in a new variable so that after paging, we can mark the previously selected records.
    this.previousSelctedRows = this.selectedRows.map(({ Id }) => Id);
     */
    setSelectedRows(event) {
        this.selectedRows = event.detail.selectedRows;
    }
    /**
     * Add selected records. This is called on click of the Save button and in turn calls the apex method.
     *
     */
    addRecords() {
        this.isLoading = true;
        let idList = [];
        /* Loop over the selected Rows*/
        for(const entry in this.selectedRows) {
            if(this.selectedRows[entry].Id){
                idList.push(this.selectedRows[entry].Id);
            }
        }
        addSelectedRecords( {idsToAddList: idList, objId: this.recordId } )
          .then( data => {
              if(data.statusVal) {
                this.closeModal();
                const evt = new ShowToastEvent({
                    title: 'Success!',
                    message: data.successCount===1 ? data.successCount+' Order Product was created' : data.successCount+' Order Products were created',
                    variant: 'success'
                });
                this.selectedRows = [];
                this.previousSelctedRows = [];
                refreshApex(this.toggleWindow);
                refreshApex(this.wiredRowCount); // now that data has been Added, udpate the total number of rows.
                return refreshApex(this.wiredDataFetch)
                .then(() => {
                    this.isLoading = false;
                    this.dispatchEvent(evt);
                });   // now that data has been Added, update the records data set to remove the Added Assets from cache.
              }else{
                this.isLoading =false;
                this.closeModal();
                this.selectedRows = [];
                this.previousSelctedRows = [];
                refreshApex(this.toggleWindow);
                refreshApex(this.wiredRowCount); // now that data has been Added, udpate the total number of rows.
                return refreshApex(this.wiredDataFetch);
              }
          }).catch(error => {
              this.berrorMsg= error.body.message;
              this.berror=true;
              this.isLoading = false;
            console.log('ERROR FETCHING DATA: ' + JSON.stringify(error)); });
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
 * To display the Save Button only if any rows Selected
 * */
    get noRowsSelected(){
        /*If rows are selected **/
        if(this.selectedRows){
            if(this.selectedRows.length === 0){
                this.isLoading = false;
                return true;
            }else{
                this.isLoading = false;
                return false;
            }
        }else{
            return true;
        }
    }
/**
 * This will refreshes the Table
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
 * This will closes the Modal Window
 */
closeModal() {
        this.resetDataTable();
        refreshApex(this.toggleWindow);
        refreshApex(this.wiredRowCount); // now that data has been Added, udpate the total number of rows.
        refreshApex(this.wiredDataFetch);
        return refreshApex(this.wiredDataFetch)
        .then(() => {
            this.isLoading = false;
            this.dispatchEvent( new CustomEvent('quit') );
        });
    }
/**
 * This Function will renders the post component is got load.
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
