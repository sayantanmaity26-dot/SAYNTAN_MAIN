({
    pssPreview: function(component) {
        var action = component.get('c.fetchwrapperDataPSS');     
        action.setParams({ 
            passDataPreview : component.get("v.wrapPSSDataListJSON") 
        });
        
        action.setCallback(this, function(actionResult) {
            var response = actionResult.getReturnValue();
            component.set('v.wrapPSSDataList',response);
            
            console.log('Order Deatils :'+JSON.stringify(response));
        });
        $A.enqueueAction(action);
    },
})