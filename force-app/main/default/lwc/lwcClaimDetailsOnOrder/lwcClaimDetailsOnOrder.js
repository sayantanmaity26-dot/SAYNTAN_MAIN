import { LightningElement, wire ,api} from 'lwc';
import getClaimsData from '@salesforce/apex/claimDetailsController.getClaimsData';
import { FlowNavigationFinishEvent } from 'lightning/flowSupport';
import { getRecordId } from 'lightning/pageReferenceUtils';

const DELAY_TIME = 100; 
export default class LwcClaimDetailsOnOrder extends LightningElement {
    gridData;
    error;
    expandedRows = [];
    @api orderId;
    isLoading = true;
    
     connectedCallback() {
        setTimeout(() => {
            this.handelResponseData();
        }, DELAY_TIME);
    }
 
    async handelResponseData(){
    this.isLoading = true; 
    getClaimsData({ strOrderId: this.orderId})
        .then(result => {
            if (result.includes('does not exist')) {
                // Handle the case where the data contains 'does not exist'
                this.error = 'There are no claims for the Order. Please check later.';
                this.gridData = undefined;
            } else {
                // Handle the case where data exists
                const parsedData = JSON.parse(result);
                this.gridData = this.claimsData(parsedData);
                this.expandedRows = this.collectExpandedRows(this.gridData);
                this.error = undefined;
            }
        })
        .catch(error => {
            console.error(error);
            this.error = 'Failed to get Claim Details, please contact System Admin';
        })
        .finally(() => {
            console.log('done.');
            this.isLoading = false;
        })
}



    getorderDescription(orderType) {
        if(orderType == 'ZCRQ'){
            return 'Miscellaneous Credit Memo-Qty'
        }
        if(orderType == 'ZDRQ'){
            return 'Miscellaneous Debit Memo-Qty'
        }
        if(orderType == 'ZCR'){
            return 'Miscellaneous Credit Memo- NO Qty'
        }
        if(orderType == 'ZDR'){
            return 'Miscellaneous Debit Memo- NO Qty'
        }
        if(orderType == 'ZRR'){
            return 'Return Authorization Request '
        }
        if(orderType == 'RE'){
            return 'Return Order '
        }
        if(orderType == 'ZRF'){
            return 'Refusal Order '
        }
        if(orderType == 'CR'){
            return 'Return Credit Memo Request'
        }
        if(orderType == 'DR'){
            return 'Return Debit Memo Request '
        }
        
 
    }

    formatDateString(dateStr) {
        // Assuming the format is YYYYMMDD
        let year = dateStr.substring(0, 4);
        let month = dateStr.substring(4, 6);
        let day = dateStr.substring(6, 8);

        // Return the date in Salesforce's expected format
        return `${year}-${month}-${day}`;
    }
    
    claimsData(data) {
        return data.items.map((invoice, invoiceIndex) => ({
            name: `InvoiceNumber - ${invoice.invoiceNumber}`,
            id: `invoice-${invoiceIndex}`,
            _children: invoice.items.map((order, orderIndex) => ({
                name: `OrderNumber - ${order.orderNumber}`,
                orderType: order.orderType,
                orderDescription : this.getorderDescription(order.orderType),
                billingBlock: order.billingBlock,
                creditDebitMemoNumber: order.creditDebitMemoNumber,
                invoiceDate: this.formatDateString(order.invoiceDate),
                id: `order-${invoiceIndex}-${orderIndex}`,
                _children: order.items.map((product, productIndex) => ({
                    productName: product.productName,
                    productCode: product.productCode,
                    qty: product.qty,
                    amount: product.amount,
                    price: product.price,
                    name: '',
                    id: `product-${invoiceIndex}-${orderIndex}-${productIndex}`
                }))
            }))
        }));
    }

   
    
 
    collectExpandedRows(data) {
        const expandedRows = [];
       const collectIds = (items) => {
            items.forEach(item => {
            expandedRows.push(item.id);
                if (item._children && item._children.length > 0) {
                    collectIds(item._children);
                }
            });
        };
 
        collectIds(data);
        return expandedRows;
    }
   

    handlecancelFlow() {
        // Close the flow
        
        const finishEvent = new FlowNavigationFinishEvent();
        this.dispatchEvent(finishEvent);
    }
 
    gridColumns = [
        { label: 'Name', fieldName: 'name' },
        { label: 'Order Type', fieldName: 'orderType' },
        { label: 'Order Description', fieldName: 'orderDescription' },
        { label: 'Billing Block', fieldName: 'billingBlock' },
        { label: 'Credit/Debit Memo Number', fieldName: 'creditDebitMemoNumber' },
        { label: 'Invoice Date', fieldName: 'invoiceDate' },
        { label: 'Product Name', fieldName: 'productName' },
        { label: 'Product Code', fieldName: 'productCode' },
        { label: 'Quantity', fieldName: 'qty' },
        { label: 'Amount', fieldName: 'amount' },
        { label: 'Price', fieldName: 'price' }
    ];
}