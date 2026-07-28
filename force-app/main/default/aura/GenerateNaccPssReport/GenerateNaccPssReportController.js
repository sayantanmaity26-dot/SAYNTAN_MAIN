({
	doInit: function(component, event, helper) {
        helper.detailsOrder(component);
        //console.log('In controller');
    },
    
    handleCancel: function(component, event, helper) {
        if (confirm('Are you sure you want to cancel?') == true){
        $A.get('e.force:refreshView').fire();
        }
         //Added for NCPSL-15690
    },
    
    handleCreateOrder: function(component, event, helper) {
       var createOrder=component.get("v.accDetailsPSS");
       //*********** NCPSL-19896 starts ************
       let button = event.getSource();
       button.set('v.disabled',true);
       //*********** NCPSL-19896 ends ************
       
        helper.createOrders(component,createOrder);
        //helper.kitAccSum(component);
        //*********** NCPSL-19896 starts ************
        button.set('v.disabled',false);
        //*********** NCPSL-19896 ends ************
            
    },
      // function automatic called by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // remove slds-hide class from myLoadingSpinner
        var spinner = component.find("myLoadingSpinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
     
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // add slds-hide class from myLoadingSpinner    
        var spinner = component.find("myLoadingSpinner");
        $A.util.addClass(spinner, "slds-hide");
    },
    
    downLoadReport : function(component,event,helper){
        console.log('Inside JS');
        var record = [];
        var hederName;
        var hederNameCount;
        var validData=component.get("v.accDetailsPSS");
        var uniquePOvalue = component.get('v.poIdentifier');
        var compedField = component.get('v.compedFieldFrFlw');
        var shipYear = component.get('v.year');
        var shippingDate = component.get('v.shipDate');
        var shippingCharge = component.get('v.shipCharge');
        var compedValue;
        var totalAccount = validData.length;
        var totalQuantity;        
         // *********** NCPSL-18096 starts************ //
         var orderDesc=component.get("v.orderDescription");
         console.log('Order Description'+ orderDesc);
         //*********** NCPSL-18096 ends************ //
         // *********** NCPSL-18824 starts************ //
        var sapidvsponumber=component.get('v.ponumberbysapid');
        // *********** NCPSL-18824 Ends************ //
        if(compedField == true){
            console.log('if comped');
            compedValue = 'Yes'
        }
        else{
            console.log('else comped');
            compedValue = 'No'
        }
        
        //Creating Header rows for Summary table
        hederName='Total Number of Customers';
        for ( var i = 0; i < validData.length; i++ ) {
            console.log('Inside summary data');
            
            for(var j=0;j<validData[i].Product.length;j++)
            {      
                hederName=hederName+'#Total '+validData[i].Product[j].SKU;                  
            };
            break;
        }
        record.push(hederName);
        //Creating Header rows for Summary table ends
        
        //Creating Header Count for Summary table
        hederNameCount=validData.length;
        for ( var i = 0; i < validData.length; i++ ) {
            console.log('Inside summary data');
            
            for(var j=0;j<validData[i].Product.length;j++)
            {          
                console.log('Inside valid.kit data');
                var prodQty = validData[i].Product[j].Quantity;
                totalQuantity =(parseInt(totalAccount))*(parseInt(prodQty));
                hederNameCount=hederNameCount+'#'+totalQuantity;                
            }
            
            break;
        }
         record.push(hederNameCount);
         
        
        for ( var i = 0; i < validData.length; i++ ) {
            console.log('Inside valid data');
            for(var j=0;j<validData[i].Product.length;j++)
            {
                console.log('Inside valid.kit data');
                var prodSku = validData[i].Product[j].SKU;
                // *********** NCPSL-18824 starts************ //
                //console.log('check Value');
                //console.log(sapidvsponumber.length);
                var ponumber;
                for(var k =0; k<sapidvsponumber.length;k++){
                    //console.log(sapidvsponumber[k].value);
                    // console.log(sapidvsponumber[k].key);
                    //console.log(validData[i].SAPID);
                    if(sapidvsponumber[k].key == validData[i].SAPID){
                        ponumber = sapidvsponumber[k].value;
                    }  
                }
               // console.log(ponumber);
                // *********** NCPSL-18824 Ends************ //
                record.push({
                    SAPId:validData[i].SAPID,
                    AccName:validData[i].accName,
                    // *********** NCPSL-18824 starts************ //
                    UniquePO:ponumber,
                    Orderdesc:orderDesc,
                    // *********** NCPSL-18824 Ends************ //                    
                    Year:shipYear,
                    Shipdate:shippingDate,
                    ShippingCharge:shippingCharge,
                    Comped:compedValue,
                    ProductSKU:prodSku,
                    ProductName:validData[i].Product[j].Name,
                    Quantity:validData[i].Product[j].Quantity
                });
            }
            
        }
        
        //summary rec preparations ends here
        //console.log('record --> '+JSON.stringify(record));
      
        // call the helper function which "return" the CSV data as a String   
        var csv = helper.convertArrayOfObjectsToCSV(component,record);   
        if (csv == null){return;} 
        
        // ####--code for create a temp. <a> html tag [link tag] for download the CSV file--####     
        var hiddenElement = document.createElement('a');
        const reportName=orderDesc.substring(0,10)+' ' +' Validation';
       // var poName = uniquePOvalue+' ' +'Validation';
        hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURIComponent(csv);
        hiddenElement.target = '_self'; 
        hiddenElement.download = reportName+'.csv';  // CSV file Name* you can change it.[only name not .csv] 
        document.body.appendChild(hiddenElement); // Required for FireFox browser
        hiddenElement.click(); // using click() js function to download csv file
    },
})