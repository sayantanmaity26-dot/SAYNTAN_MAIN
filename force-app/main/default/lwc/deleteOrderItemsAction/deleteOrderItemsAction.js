import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import fetchOrderItems from '@salesforce/apex/DeleteOrderProductsApex.fetchOrderItems';
import deleteOrderItems from '@salesforce/apex/DeleteOrderProductsApex.deleteOrderItems';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

// Usage Code → Label (TAP only)
const USAGE_CODE_TO_LABEL = {
    '000': 'Loan',
    '010': 'Sale'
};

// Record Type Groups
const TA_PLACEMENT_RECORD_TYPES = new Set([
    'NCP_DRAFT_TAP_ORDER',
    'NCP_DRAFT_TAP_EVENT'
]);

const TA_RETRIEVAL_RECORD_TYPES = new Set([
    'NCP_DRAFT_TAR_ORDER',
    'NCP_DRAFT_TAR_EVENT'
]);

// FG ORDER COLUMNS
const FG_COLUMNS = [
    { label: 'Product', fieldName: 'productName', initialWidth: 240 },
    { label: 'Product SKU', fieldName: 'SKU__c', initialWidth: 130 },
    { label: 'Active', fieldName: 'Active__c', type: 'boolean', initialWidth: 90 },
    { label: 'Quantity', fieldName: 'Quantity', type: 'number', initialWidth: 110 },
    { label: 'Unit Price', fieldName: 'UnitPrice', type: 'currency', initialWidth: 120 },
    { label: 'Discount', fieldName: 'Discount__c', type: 'percent', initialWidth: 110 },
    { label: 'Comped?', fieldName: 'Comped__c', type: 'boolean', initialWidth: 100 }
];

// TA BASE COLUMNS
const TA_BASE_COLUMNS = [
    { label: 'Product', fieldName: 'productName', initialWidth: 240 },
    { label: 'Product SKU', fieldName: 'SKU__c', initialWidth: 130 },
    { label: 'Active', fieldName: 'Active__c', type: 'boolean', initialWidth: 90 },
    { label: 'Quantity', fieldName: 'Quantity', type: 'number', initialWidth: 110 },
    { label: 'Unit Price', fieldName: 'UnitPrice', type: 'currency', initialWidth: 120 },
    { label: 'Discount', fieldName: 'Discount__c', type: 'percent', initialWidth: 110 }
];

// TA – PLACEMENT
const TA_PLACEMENT_COLUMNS = [
    ...TA_BASE_COLUMNS,
    { label: 'Ownership Status', fieldName: 'usageLabel', initialWidth: 160 },
    { label: 'Refurbished Item?', fieldName: 'Refurbished_Item__c', type: 'boolean', initialWidth: 150 },
    { label: 'Ready to Submit?', fieldName: 'Ready_to_Submit__c', type: 'boolean', initialWidth: 160 }
];

// TA – RETRIEVAL
const TA_RETRIEVAL_COLUMNS = [
    ...TA_BASE_COLUMNS,
    { label: 'Ownership Status', fieldName: 'Ownership_Status__c', initialWidth: 180 },
    { label: 'Refurbished Item?', fieldName: 'Refurbished_Item__c', type: 'boolean', initialWidth: 150 },
    { label: 'Ready to Submit?', fieldName: 'Ready_to_Submit__c', type: 'boolean', initialWidth: 160 }
];

export default class DeleteOrderItemsAction extends NavigationMixin(LightningElement) {

    @api recordId;
    @track orderItems = [];
    @track columns = [];
    selectedRows = [];

    refreshToken = 0;

    @wire(fetchOrderItems, {
        orderId: '$recordId',
        refreshToken: '$refreshToken'
    })
    wiredItems({ data, error }) {
        if (data) {
            this.orderItems = data.items.map(row => ({
                ...row,
                productName: row.Product2?.Name,
                usageLabel: USAGE_CODE_TO_LABEL[row.Usage__c] || row.Usage__c
            }));

            if (data.orderMode === 'FG') {
                this.columns = [...FG_COLUMNS];
            } else if (TA_PLACEMENT_RECORD_TYPES.has(data.recordTypeDevName)) {
                this.columns = [...TA_PLACEMENT_COLUMNS];
            } else if (TA_RETRIEVAL_RECORD_TYPES.has(data.recordTypeDevName)) {
                this.columns = [...TA_RETRIEVAL_COLUMNS];
            } else {
                this.columns = [...FG_COLUMNS];
            }
        } else if (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to load Order Products',
                'error'
            );
        }
    }

    @api invoke(actionContext) {
        this.recordId = actionContext.recordId;
        this.selectedRows = [];
        this.refreshToken = Date.now();
    }

    handleRowSelection(event) {
        this.selectedRows = event.detail.selectedRows;
    }

    handleDelete() {
        if (this.selectedRows.length === 0) {
            this.showToast(
                'Error',
                'Please select at least one product to delete.',
                'error'
            );
            return;
        }

        deleteOrderItems({
            orderItemIds: this.selectedRows.map(r => r.Id)
        })
        .then(() => {
            this.showToast(
                'Success',
                'Order Products deleted successfully',
                'success'
            );

            this.dispatchEvent(new CloseActionScreenEvent());

            setTimeout(() => {
                window.location.reload();
            }, 800);
        })
        .catch(error => {
            this.showToast(
                'Error',
                error?.body?.message || 'Failed to delete Order Products',
                'error'
            );
        });
    }
    closeAction() {
    this.dispatchEvent(new CloseActionScreenEvent());
    }
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}