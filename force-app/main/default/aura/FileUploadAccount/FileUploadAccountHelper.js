({
    CSV2JSON: function (component,csv) {
        //console.log('@@@ Incoming csv = ' + csv);
        
        //var array = [];
        var arr = []; 
         
        arr =  csv.split('\n');
       // console.log('@@@ arr = '+arr);        
        arr.pop();
        //console.log('@@@ arr pop= '+arr);
        var jsonObj = [];
        var headers = arr[0].split(',');
        //console.log('headers -->  '+ headers);
        //console.log('headers zeroth -->  '+ headers[0]);
        //******NCPSL-18096 starts------->
        if(headers.length ==2 && headers[0].trim()=='Customer SAP ID' && headers[1].trim()=='PO Number'){
            for(var i = 1; i < arr.length; i++) {
            var data = arr[i].split(',');
            var obj = {};
            for(var j = 0; j < data.length; j++) {
                obj[headers[j].trim().replace(/\s/g,'')] = data[j].trim();
                //console.log('@@@ obj headers = ' + obj[headers[j].trim()]);
            }
            jsonObj.push(obj);
        }
        var json = JSON.stringify(jsonObj);
        console.log('@@@ json = '+ json);
        return json;
            
        }
        else{
            return 'Invalid File Template';
        }
        
    },
    
    CreateAccount : function (component,jsonstr){
        //console.log('@@@ jsonstr' + jsonstr);
        var action = component.get("c.insertData");
        //console.log('@@@ Server Action' + action);    
        action.setParams({
            "strfromlex" : jsonstr
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var resp = response.getReturnValue();
            // alert(state);
            if (state === "SUCCESS") {  
                console.log("Accounts Inserted Succesfully");  
                component.set('v.objUploadAccountfromLEX', response.getReturnValue());
                //console.log('ListOfAcc :: '+JSON.stringify(resp.validAccList));
                component.set('v.ListOfAcc',JSON.stringify(resp.validAccList));
                //*********** NCPSL-18096 starts************//
                component.set('v.listSapIdvsPo',JSON.stringify(resp.lstsapIdPo));
                //console.log('listSapIdvsPo :: '+JSON.stringify(resp.lstsapIdPo))
                 //*********** NCPSL-18096 ends************//
                component.set("v.tableVisibility",true);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                    alert('Unknown');
                }
            }
        }); 
        
        $A.enqueueAction(action);    
        
    },
    
    convertArrayOfObjectsToCSV : function(component,objectRecords){
        // declare variables
        var csvStringResult, counter, keys, columnDivider, lineDivider;
        var colKey;
        
        // check if "objectRecords" parameter is null, then return from function
        if (objectRecords == null || !objectRecords.length) {
            return null;
         }
        //console.log('objectRecords:' +objectRecords);
        columnDivider = ',';
        lineDivider =  '\n';
        // Added SAP account status and Order block as a part of Jira #NCPSL-15839
        keys = ['SAPID','accName','accFSM','accBanner','accSegment','accNCPStatus','SAPaccStatus',
                'orderBlock','accUpdateStatus'];  
        // Added SAP account status and Order block as a part of Jira #NCPSL-15839
        colKey = ['Customer SAP ID','Customer Name','FSM','Banner','Segment','NCP Account Status',
                  'SAP Account Status','Order Block','Upload Status'];
        csvStringResult = '';
        csvStringResult += colKey.join(columnDivider);
        csvStringResult += lineDivider;
        
        for(var i=0; i < objectRecords.length; i++){   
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
        return csvStringResult;        
    },
        
})