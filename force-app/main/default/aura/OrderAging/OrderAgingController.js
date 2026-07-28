({
    myAction : function(component, event, helper) {
        var updateId = [];
        var getAllId = component.find("boxPack");
        // console.log('getAllId',getAllId);
        if(! Array.isArray(getAllId)){
            if (getAllId.get("v.value") == true) {
                updateId.push(getAllId.get("v.text"));
            }
        }else{
            
            for (var i = 0; i < getAllId.length; i++) {
                if (getAllId[i].get("v.value") == true) {
                    updateId.push(getAllId[i].get("v.text"));
                }
            }
        } 
        console.log('UpdateId',updateId)
        var action = component.get('c.CallingBatchclass');
        action.setParams({
            "OrderId": updateId
        });
        action.setCallback(this, function(response) {
            
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                $A.get('e.force:refreshView').fire();
            }
        });
        $A.enqueueAction(action);
    },
    checkboxSelect: function(component, event, helper) {
        // get the selected checkbox value  
        var selectedRec = event.getSource().get("v.value");
        // get the selectedCount attrbute value(default is 0) for add/less numbers. 
        var getSelectedNumber = component.get("v.selectedCount");
        // check, if selected checkbox value is true then increment getSelectedNumber with 1 
        // else Decrement the getSelectedNumber with 1     
        if (selectedRec == true) {
            getSelectedNumber++;
        } else {
            getSelectedNumber--;
        }
        // set the actual value on selectedCount attribute to show on header part. 
        component.set("v.selectedCount", getSelectedNumber);
    },
    
    // For select all Checkboxes 
    selectAll: function(component, event, helper) {
        //get the header checkbox value  
        var selectedHeaderCheck = event.getSource().get("v.value");
        // get all checkbox on table with "boxPack" aura id (all iterate value have same Id)
        // return the List of all checkboxs element 
        var getAllId = component.find("boxPack");
        //console.log('inselect all',getAllId);
        // If the local ID is unique[in single record case], find() returns the component. not array   
        if(! Array.isArray(getAllId)){
            if(selectedHeaderCheck == true){ 
                component.find("boxPack").set("v.value", true);
                component.set("v.selectedCount", 1);
            }else{
                component.find("boxPack").set("v.value", false);
                component.set("v.selectedCount", 0);
            }
        }else{
            // check if select all (header checkbox) is true then true all checkboxes on table in a for loop  
            // and set the all selected checkbox length in selectedCount attribute.
            // if value is false then make all checkboxes false in else part with play for loop 
            // and select count as 0 
            if (selectedHeaderCheck == true) {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", true);
                    component.set("v.selectedCount", getAllId.length);
                }
            } else {
                for (var i = 0; i < getAllId.length; i++) {
                    component.find("boxPack")[i].set("v.value", false);
                    component.set("v.selectedCount", 0);
                }
            } 
        }  
        
    },
    displayfilter : function(component, event, helper) {
        component.set('v.showfilter',!component.get('v.showfilter'));
    },
    Find : function(component, event, helper) {
        //step 1: call apex
        //Set parameter values.
        var orderfrom=component.get('v.datefrom');
        var orderto=component.get('v.dateto');
        var orderstatus=component.get('v.OrderStatus');
        var inputOrderFrom = component.find('OrderDateFrom');
        var inputOrderTo = component.find('OrderDateTo');
        var inputOrderstatus = component.find('OrderStatusId');
        inputOrderFrom.setCustomValidity('');
        inputOrderFrom.reportValidity();
        inputOrderTo.setCustomValidity('');
        inputOrderTo.reportValidity();
        inputOrderstatus.setCustomValidity('');
        inputOrderstatus.reportValidity();
        if(orderfrom == null || orderto === null || orderstatus.length == 0){
            if(orderfrom == null){
                component.find("OrderDateFrom").setCustomValidity('Complete this field.');
                component.find("OrderDateFrom").reportValidity();
            }
            if(orderto == null){
                inputOrderTo.setCustomValidity('Complete this field.');
                inputOrderTo.reportValidity();
            }
            if(orderstatus.length == 0){
                inputOrderstatus.setCustomValidity('Complete this field.');
                inputOrderstatus.reportValidity();
            }
        }else{ 
         component.set("v.selectedCount",0);
            if(component.get('v.showDetail') == true){
                component.find('box3').set('v.value', false);
            }
         let act = component.get('c.getorderfilter');   
        var params = {"OrderDateFrom":orderfrom,"OrderDateTo":orderto,"Orderstatus":orderstatus};
        act.setParams(params);
        //step 3: call back function definition
        act.setCallback(this, function(response){
            console.log(response.getState());
            var state = response.getState();
            if(state === "SUCCESS"){
                console.log(response.getReturnValue());
                if(response.getReturnValue() != null ){
                    component.set('v.showDetail',true); 
                    component.set('v.accs', response.getReturnValue());
                    component.set('v.today',orderfrom);
                }else{
                    component.set('v.showDetail',false);
                    component.set('v.today',orderfrom);
                }   
            }else if(state === "ERROR"){
                var errors = act.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if (state === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            } 
        });
        //step 2 - push to the server queue
        $A.enqueueAction(act);
        }
    },
    handleChange: function (cmp, event) {
        // This will contain an array of the "value" attribute of the selected options
        var selectedOptionValue = event.getParam("value"); 
    },
    doinit : function(component, event, helper) {
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
        component.set('v.today', today);
        let act = component.get('c.getOrders');
        //step 3: call back function definition
        act.setCallback(this, function(response){
            console.log(response.getState());
            var state = response.getState();
            if(state === "SUCCESS"){
                console.log(response.getReturnValue());
                if(response.getReturnValue() != null ){
                    component.set('v.showDetail',true); 
                    component.set('v.accs', response.getReturnValue());
                    component.set('v.today',orderfrom);
                }else{
                    component.set('v.showDetail',false);
                    component.set('v.today',orderfrom);
                }   
            }else if(state === "ERROR"){
                var errors = act.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if (state === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            } 
        });
        //step 2 - push to the server queue
        $A.enqueueAction(act);
    },
    // function automatic called by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for displaying loading spinner 
        component.set("v.spinner", true); 
    },
    
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hiding loading spinner    
        component.set("v.spinner", false);
    },
    handleClick: function (component, event, helper) {
        var recId = event.currentTarget.dataset.id;
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": recId
        });
        navEvt.fire();
    }  
})