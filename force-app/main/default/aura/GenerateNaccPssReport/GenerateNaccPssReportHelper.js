({
	detailsOrder: function(component) {
        var action = component.get('c.fetchPSSOrderData');
        var product = component.get('v.productRec');
        var accountdtls = component.get('v.accountRec');
        var compedFieldFrFlw = component.get('v.compedFieldFrFlw');
       //console.log('accountdtls ----> '+ accountdtls);
       //console.log('product ---> '+product);
        action.setParams({
            "product" : product,
            "accountdtls" : accountdtls
        });
        action.setCallback(this, function(actionResult) {
            var response = actionResult.getReturnValue();
            component.set('v.accDetailsPSS',response);
            component.set('v.compedField',compedFieldFrFlw);
            //console.log('Order Deatils :'+JSON.stringify(response));
        });
        $A.enqueueAction(action);
        // *********** NCPSL-18824 starts************ //
        var action1 = component.get('c.parseSAPIdandPONumber');
        var sapidvsponumber=component.get('v.sapPoNumberMap');
        action1.setParams({
            "sapidvsponumber":sapidvsponumber,
        });
        action1.setCallback(this, function(response) {
            console.log(response);
            console.log('v.ponumberbysapid');
            var custs = [];
                var conts = response.getReturnValue();
                for(var key in conts){
                    custs.push({value:conts[key], key:key});
                }
                component.set("v.ponumberbysapid", custs);
            console.log(custs);
            //component.set('v.ponumberbysapid',response.getReturnValue());
        });
        $A.enqueueAction(action1);
        // *********** NCPSL-18824 Ends************ //
    },
    
    createOrders: function(component,createOrder) {
        // **********NCPSL-19896 Starts***********
        var spinner = component.find("myLoadingSpinner");
        $A.util.removeClass(spinner, "slds-hide");
        //  *********** NCPSL-19896 ends************ 
        var action = component.get('c.orderCreation');
        var compedField = component.get('v.compedFieldFrFlw');
        var shipYear = component.get('v.year');
        var uniqueIdentifier = component.get('v.poIdentifier');
        var shippingDate = component.get('v.shipDate');
        // *********** NCPSL-18096 starts************ 
        var sapidvsponumber=component.get('v.sapPoNumberMap');
        var orderDesc=component.get('v.orderDescription');
        action.setParams({
            "orderParameter":JSON.stringify(createOrder),
            "compedField" : compedField,
            "shippingDate" : shippingDate,
            "uniqueIdentifier" : uniqueIdentifier,
            "shipYear" : shipYear,
            "sapidvsponumber":sapidvsponumber,
            "orderDesc":orderDesc
        });
        //   *********** NCPSL-18096 ends************ 
        action.setCallback(this, function(response){
            /*var state = response.getState();
            if (state === "SUCCESS") {
               // component.set("v.pssAccKitSum", response.getReturnValue());
                //console.log('Kit Acc Deatils :'+JSON.stringify(response.getReturnValue()));
            }
        });*/
            if( $A.get('$Browser.formFactor') === 'TABLET'){
                var state = response.getState();
                var toast = $A.get('e.force:showToast');
                if ( state === 'SUCCESS') {
                    var ret = response.getReturnValue();
                    if ( !ret ) {
                        toast.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Your Pre-Scheduled Shipment Orders have been initiated. Once the Orders have been created successfully, you will be notified',
                            'duration'  : '10000',
                            'mode'      : 'dismissible',
                            'type'      : 'success'
                        } );
                    }
                } else if ( state === 'ERROR') {
                    toast.setParams( {
                        'title'     : 'Error',
                        'message'   : 'Something went wrong with order creation- please, try again',
                        'type'      : 'error'
                    } );
                }
                // **********NCPSL-19896 Starts***********
               $A.util.addClass(spinner, "slds-hide");
               // **********NCPSL-19896 END***********
                toast.fire();
                window.setTimeout(
                    $A.getCallback(function() {
                        window.location.reload();
                    }), 3000
                );

            }
            if( $A.get('$Browser.formFactor') !== 'TABLET'){
                var state_new = response.getState();
                var toast_new = $A.get('e.force:showToast');
                if ( state_new === 'SUCCESS') {
                    var ret_new = response.getReturnValue();
                    if ( !ret_new ) {
                        toast_new.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Your Pre-Scheduled Shipment Orders have been initiated. Once the Orders have been created successfully, you will be notified',
                            'type'      : 'success'
                        } );
                    } else {
                        toast_new.setParams( {
                            'title'     : 'An error occurred',
                            'message'   : ret_new,
                            'type'      : 'error'
                        } );
                    }
                } else if ( state_new === 'ERROR') {
                    toast_new.setParams( {
                        'title'     : 'Error',
                        'message'   : 'Something went wrong with order creation- please, try again',
                        'type'      : 'error'
                    } );
                }
                //  *********** NCPSL-19896 starts ************
               $A.util.addClass(spinner, "slds-hide");
               //  *********** NCPSL-19896 ends************
                toast_new.fire();
                $A.get('e.force:refreshView').fire();
            }
        } );
        $A.enqueueAction(action);
    },
    
    convertArrayOfObjectsToCSV : function(component,objectRecords){
        // declare variables
        var csvStringResult, counter, keys, columnDivider, lineDivider,csvHeaderResult;
        var colKey;
        
        // check if "objectRecords" parameter is null, then return from function
        if (objectRecords == null || !objectRecords.length) {
            return null;
        }
        
        //console.log('objectRecords:' +objectRecords);
        
        columnDivider = ',';
        lineDivider =  '\n';
        // Added UniquePO,Orderdesc,PO Number,Order Description as a part of NCPSL-18824
        keys = ['SAPId','AccName','UniquePO','Orderdesc','Year','Shipdate','ShippingCharge','Comped','ProductSKU','ProductName','Quantity'];
        colKey = ['Customer Number','Customer Name','PO Number','Order Description','Year','Ship Date','Shipping Charge','Comped?','Product SKU','Product Name','Quantity'];
        csvStringResult = '';
        csvStringResult += colKey.join(columnDivider);
        csvStringResult += lineDivider;
        csvHeaderResult='';
        
        //Creating Summary table rows and count addition to CSV
        var hederString=JSON.stringify(objectRecords[0]); 
        var hederCountString=JSON.stringify(objectRecords[1]); 
        
        var hederSplitArr = hederString.split("#");              
        var hederCountSplitArr = hederCountString.split("#");
        
        //Prepare header row of the Summary table
        csvHeaderResult+=hederSplitArr.join(columnDivider);
        csvHeaderResult=this.removeQuotes(csvHeaderResult);
        csvHeaderResult+=lineDivider;
        
        //Prepare data row of the Summary table      
        var flatRow=hederCountSplitArr.join(columnDivider);
        flatRow=this.removeQuotes(flatRow);
        csvHeaderResult+=flatRow;
        
        //Adding blank lines
        for(var divider=0;divider<2;divider++)
        {
            csvHeaderResult+=lineDivider;
        }
        csvHeaderResult+=lineDivider;
        
        //Creating Header rows and count addition to CSV ends here
        
        for(var i=2; i < objectRecords.length; i++){   
            counter = 0;
            
            for(var sTempkey in keys) {
                var skey = keys[sTempkey] ;  
                // add , [comma] after every String value,. [except first]
                if(counter > 0){ 
                    csvStringResult += columnDivider; 
                }   
                var records = objectRecords[i][skey];
                if(records == null){
                    records = ' ';
                }
                csvStringResult += '"'+ records +'"'; 
                
                counter++;
                
            } // inner for loop close 
            csvStringResult += lineDivider;
        }// outer main for loop close 
        csvHeaderResult+=csvStringResult;
        //return csvStringResult;      
        return csvHeaderResult;          
    },
    
    removeQuotes:function(a) {
        var fIndex = a.indexOf('"');
        var lIndex = a.lastIndexOf('"');
        if(fIndex >= 0 && lIndex >= 0){
            a = a.substring(fIndex+1, lIndex);
        }
        console.log('remove :'+a);
        return a;
        
    }
})