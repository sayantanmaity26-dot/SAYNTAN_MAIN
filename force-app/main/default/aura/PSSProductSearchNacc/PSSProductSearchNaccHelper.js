({      
    getKitList: function(component, event) {
        var action = component.get('c.getAllProductRecords');
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            var toastReference = $A.get("e.force:showToast");
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var currentData = component.get('v.kits'); 
                //component.set("v.totalRows",records.totalRecords);
                component.set("v.kits",records.productsList);
                component.set("v.alldata",records.productsList);
               // console.log('Init SelectedProduct '+ component.get('v.selectedProduct'));
                
            }
            else{ // if any callback error, display error msg
                toastReference.setParams({
                    "type" : "Error",
                    "title" : "Error",
                    "message" : 'An error occurred during Initialization '+state,
                    "mode" : "sticky"
                });
                toastReference.fire();
            }
        });
        $A.enqueueAction(action);
    },
})