({

    doInit: function(component, event, helper) {
        var action = component.get('c.getRecord');   
        var recordid = component.get('v.recordId');
        var cmpTarget = component.find('changeIt');
        console.log(' record :'+recordid);
        action.setParams({
            "recordId" : recordid
        });
        action.setCallback(this, function(actionResult) {
            var response = actionResult.getReturnValue();            
            console.log(' ReturnValue :'+JSON.stringify(response));
            component.set('v.pricingMatrixList',response);
        });
        $A.enqueueAction(action);
        $A.util.addClass(cmpTarget, 'changeMe');

    }

})