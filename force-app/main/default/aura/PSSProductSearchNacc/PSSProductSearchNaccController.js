({
    doInit: function(component, event, helper) {
        component.set('v.mycolumns', [
            {label: 'Product Name', fieldName: 'Name', type:'text' },
            {label: 'Product SKU', fieldName: 'StockKeepingUnit', type:'text'},
            {label: 'Product Brand', fieldName: 'Product_Brand__c', type: 'Text'},
            {label: 'Type', fieldName: 'Type__c', type: 'Text'},
            {label: 'Sell Unit of Measure', fieldName: 'Sales_UoM__c', type: 'Text'}
        ]);
        
        var availableActions = component.get('v.availableActions');
        for (var i = 0; i < availableActions.length; i++) {
            if (availableActions[i] == "PAUSE") {
                component.set("v.canPause", true);
            } else if (availableActions[i] == "BACK") {
                component.set("v.canBack", true);
            } else if (availableActions[i] == "NEXT") {
                component.set("v.canNext", true);
            } else if (availableActions[i] == "FINISH") {
                component.set("v.canFinish", true);
            }
        }
        
        helper.getKitList(component, event);
    },
    
     onButtonPressed: function(cmp, event, helper) {
      // Figure out which action was called      
      var actionClicked = event.getSource().getLocalId();
      // Fire that action
      var navigate = cmp.get('v.navigateFlow');
      navigate(actionClicked);
   },
    
    ////////////////// Above code is For Flow button in Footer ///////////////////////
    
    searchKeyChange: function(component, event,helper) {
        let searchKey = component.find("searchKey").get("v.value").toLowerCase();
        let getKit = component.get('v.alldata');
        let selectedRows = component.get("v.prevSelectedProduct");       
        
        if(!!searchKey){
            let filtered = getKit.filter((obj) =>
                        (obj.StockKeepingUnit && (obj.StockKeepingUnit.toLowerCase().indexOf(searchKey) != -1) ||
                            obj.Name.toLowerCase().indexOf(searchKey) != -1)
                                );
            for(let i=0;i<selectedRows.length;i++){
                let isSelectedIdExists = filtered.find(ele=> ele.Id == selectedRows[i]);
               
                for (let j=0;j<getKit.length;j++){
                    if(selectedRows[i]==getKit[j].Id && (! !!isSelectedIdExists)){
                        filtered.push(getKit[j]);
                        break;
                    }
                }
            }
            component.set('v.kits',filtered);
        }
        else{
            component.set('v.kits',getKit);
        }
        if(Array.isArray(selectedRows) && selectedRows.length >0){
            component.set('v.selectedProduct',selectedRows);
        }
        
        
    },
    
    updateSelectedText: function (cmp, event,helper) {
        let setRows = []; 
        let setProdname =[];        
        let selectedRows = event.getParam('selectedRows');
        let prevSelRow = cmp.get("v.prevSelectedProduct");  
        let allSelectedRow = cmp.get("v.selectedProduct");       
        cmp.set('v.selectedRows', selectedRows.length);
        
        for ( let i = 0; i < selectedRows.length; i++ ) {
            setRows.push(selectedRows[i].Id);
        }
        cmp.set("v.prevSelectedProduct", [... new Set(setRows)]);
        cmp.set("v.selectedProduct", [... new Set(setRows)]);  
        
       // console.log('selectedProduct:',JSON.stringify(cmp.get("v.selectedProduct")));
       // console.log('prevSelectedProduct:',JSON.stringify(cmp.get("v.prevSelectedProduct")));
        
        cmp.set("v.products",JSON.stringify(cmp.get("v.selectedProduct")));
        var recId = cmp.get("v.products");
        //console.log('products:',recId);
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