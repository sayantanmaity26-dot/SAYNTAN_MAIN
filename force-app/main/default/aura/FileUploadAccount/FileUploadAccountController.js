({
    init : function(cmp, event, helper) {
        // Figure out which buttons to display
        var availableActions = cmp.get('v.availableActions');
        for (var i = 0; i < availableActions.length; i++) {
            if (availableActions[i] == "PAUSE") {
                cmp.set("v.canPause", true);
            } else if (availableActions[i] == "BACK") {
                cmp.set("v.canBack", true);
            } else if (availableActions[i] == "NEXT") {
                cmp.set("v.canNext", true);
            } else if (availableActions[i] == "FINISH") {
                cmp.set("v.canFinish", true);
            }
        }
    }, 
    
    onButtonPressed: function(cmp, event, helper) {
      // Figure out which action was called
      var actionClicked = event.getSource().getLocalId();
      // Fire that action
      var navigate = cmp.get('v.navigateFlow');
      navigate(actionClicked);
   },
    
    ////////////////// Above code is For Flow button in Footer ///////////////////////
    
    handleFilesChange: function(component, event, helper) {
        var fileName = 'No File Selected..';
        component.set("v.tableVisibility",false);
        if (event.getSource().get("v.files").length > 0) {
            fileName = event.getSource().get("v.files")[0]['name'];
        }      
        var fileInput = component.find("file").get("v.files");
        // get the first file using array index[0]  
        var file = fileInput[0];
        if (file) {
            //console.log("File");
            var reader = new FileReader();
            reader.readAsText(file, "UTF-8");
            reader.onload = function (evt) {
                //console.log("EVT FN");
                var csv = evt.target.result;
                //console.log('@@@ csv file contains'+ csv);
                var jsonstr = helper.CSV2JSON(component,csv);
                if(jsonstr != 'Invalid File Template'){
                    //console.log('@@@ result = ' + jsonstr);               
                    var fileMessage='File '+fileName +' uploaded successfully';
                    component.set('v.jsonFileText',jsonstr); 
                    var cmpTarget = component.find('dynamicClass');
                    $A.util.removeClass(cmpTarget, 'slds-text-color_error');
                    $A.util.addClass(cmpTarget, 'slds-text-color_success');
                    component.set("v.fileName", fileMessage);
                    component.set("v.proceedButtonVisibility",true);
                }
                else{
                     //******NCPSL-18096 starts------->
                     var fileMessage='Please upload only a CSV file with "Customer SAP Id" and "PO Number" as the columns.';
                     //******NCPSL-18096 ends------->
                    var cmpTarget = component.find('dynamicClass');
                    $A.util.removeClass(cmpTarget, 'slds-text-color_success');
                    $A.util.addClass(cmpTarget, 'slds-text-color_error');
                    component.set("v.fileName", fileMessage);
                    component.set("v.proceedButtonVisibility",false);
                    component.set("v.tableVisibility",false);
                }
                
            }
            reader.onerror = function (evt) {
                console.log("error reading file");
            }
        }
    },
    
    createRecords:function(component, event, helper)
    {
        console.log('In create Records method');
        var recs=component.get('v.jsonFileText');
        var button = component.find('buttonid');
    	component.set('v.proceedButtonVisibility',false);
        helper.CreateAccount(component,recs);
    },
    
    downloadCsv : function(component,event,helper){
        console.log('Inside JS');
        var invalidData =component.get("v.objUploadAccountfromLEX.invalidAccList");
        var validData = component.get("v.objUploadAccountfromLEX.validAccList");
        // *********** NCPSL-18096 starts************ //
        var orderDesc=component.get("v.orderDescription");
        console.log('Order Description'+ orderDesc);
        //*********** NCPSL-18096 ends************ //
        var record = [];
        for ( var i = 0; i < invalidData.length; i++ ) {
                record.push(invalidData[i]);
        }
        for ( var i = 0; i < validData.length; i++ ) {
                record.push(validData[i]);
        }
        //console.log('record --> '+record);
        // call the helper function which "return" the CSV data as a String   
        var csv = helper.convertArrayOfObjectsToCSV(component,record);   
         if (csv == null){return;} 
        
        // ####--code for create a temp. <a> html tag [link tag] for download the CSV file--####     
	     var hiddenElement = document.createElement('a');
         // <!-- NCPSL-18096 starts -->
         //var poName = component.get("v.poIdentifier");
         const poName = orderDesc.substring(0,10);
         // <!-- NCPSL-18096 ends -->
          hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURIComponent(csv);
          hiddenElement.target = '_self'; // 
          hiddenElement.download = poName +' PSS Upload Status.csv';  // CSV file Name* you can change it.[only name not .csv] 
          document.body.appendChild(hiddenElement); // Required for FireFox browser
    	  hiddenElement.click(); // using click() js function to download csv file
        }, 
    
     // function automatic called by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // remove slds-hide class from mySpinner
        var spinner = component.find("mySpinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
     
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // add slds-hide class from mySpinner    
        var spinner = component.find("mySpinner");
        $A.util.addClass(spinner, "slds-hide");
    }
 
})