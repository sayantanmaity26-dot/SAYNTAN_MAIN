({
    detailsOrder: function(component) {
        var action = component.get('c.getPSSOrderData');
        var junctionId = component.get('v.junctionRecId');                
        action.setParams({
            "juncId" : junctionId
        });
        action.setCallback(this, function(actionResult) {            
            component.set('v.orderDetailsPSS', actionResult.getReturnValue());                        
            //console.log('Order Deatils :'+JSON.stringify(actionResult.getReturnValue()));
        }); 
        $A.enqueueAction(action);
    },
    kitAccSum: function(component) {
        var action = component.get('c.getPSSAccKitSum');
        action.setParams({
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.pssAccKitSum", response.getReturnValue());
                //console.log('Kit Acc Deatils :'+JSON.stringify(response.getReturnValue()));
            }
        });
        $A.enqueueAction(action);
    },
    
    createOrders: function(component,createOrder) {
        // **********NCPSL-19896 Starts***********
        var spinner = component.find("myLoadingSpinner");
        $A.util.removeClass(spinner, "slds-hide");
        //  *********** NCPSL-19896 ends************   
        //*******NCPSL-18553 starts 
        var action = component.get('c.createPSSOrder');
        action.setParams({
            "orderParameter":JSON.stringify(createOrder),
            "orderDescSeasonal":component.get('v.orderDesc')
        });
        // ***********NCPSL-18553 ends 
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
                // **********NCPSL-19896 Starts***********
              $A.util.addClass(spinner, "slds-hide");
              // **********NCPSL-19896 END***********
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
        //Added UniquePO,Orderdesc,PO Number,Order Description as a part of NCPSL-18824
        keys = ['SAPId','AccName','UniquePO','Orderdesc','AccSegment','AccBanner','AccFSM','PromoSeason','Year','Shipdate','ShippingCharge','kitName','kitQuantity'];
        colKey = ['Customer Number','Customer Name','PO Number','Order Description','Segment','Banner','FSM','Promo Season','Year','Ship Date','Shipping Charge','Kit','Kit Quantity'];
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