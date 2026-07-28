({
	doInit : function(component, event, helper) {
		var action = component.get('c.fetchFinancialMetrics');   
        var recordids = component.get('v.recordId');
        var cmpTarget = component.find('changeIt');
        console.log(' record :'+recordids);
        action.setParams({
            "proformaId" : recordids
        });
        action.setCallback(this, function(actionResult) {
            var response = actionResult.getReturnValue();
            component.set('v.detailsPLList',response);
            console.log(' Deatils :'+JSON.stringify(response));
            console.log(' Deatils :'+'v.detailsPLList');
        });
        $A.enqueueAction(action);
        $A.util.addClass(cmpTarget, 'changeMe');
	}
})