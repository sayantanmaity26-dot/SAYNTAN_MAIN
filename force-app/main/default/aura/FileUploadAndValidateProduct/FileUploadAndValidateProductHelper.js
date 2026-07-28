({
    CSV2JSON: function (component,csv) {
        
        var result = [];
        var lines=csv.split('\n');
        
       
        var headers=lines[0].split(',');
	    //console.log('=headers==='+headers.length+'==22==='+headers[0]);
        if(headers.length ==2 && headers[0].trim()=='Product SKU' && headers[1].trim() == 'Quantity'){
            
            for(var i=1;i<lines.length;i++){
                var obj = {};
                var currentline=lines[i].split(',');
					
                    for(var j=0;j<currentline.length;j++){
                            
                        if(headers[j].trim() == 'Product SKU' && currentline[j].trim().length ===0)
                            break;
                        else
                        	obj[headers[j].trim()] = currentline[j].trim();
                         
                    }
                    console.log('-obj---'+Object.keys(obj).length); 
                    result.push(obj);
            }
			console.log('-result---'+result.length); 
            return JSON.stringify(result); //JSON
        }
        else{
            return 'Invalid File Template';
        }
        
    },
    CreateProduct : function (component,jsonstr){
        console.log('@@@ jsonstr' + jsonstr);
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
                console.log("Products Inserted Succesfully");  
                component.set('v.objUploadProductfromLEX', response.getReturnValue());
                //console.log('ListOfAcc :: '+JSON.stringify(resp.validAccList));
                //component.set('v.ListOfProd',JSON.stringify(resp.validProdList));
                component.set('v.uploadProdWithQuantity',JSON.stringify(resp.validProdList));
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
        keys = ['ProductSkew','ProductName','active','MaterialType','prodUploadStatus'];  
        // Added SAP account status and Order block as a part of Jira #NCPSL-15839
        colKey = ['Product SKU','Product Name','Active','Material Type','Upload Status'];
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
    }


})