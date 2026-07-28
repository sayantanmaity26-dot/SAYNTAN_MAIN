({
    initData: function(component, event, helper) {
        
        /*var availableActions = component.get('v.availableActions');
        for (var i = 0; i < availableActions.length; i++) {
        if (availableActions[i] == "NEXT") {
                component.set("v.canNext", true);
        }
        }*/
        
        helper.pssPreview(component);
        //console.log('In controller');
    },
    handleNext: function(component, event, helper) {
        //alert("You clicked: " + event.getSource().get("v.label"));
        // Figure out which action was called
        var actionClicked = event.getSource().getLocalId();
        //component.set("v.value", actionClicked);
        // Fire that action
        var navigate = component.get('v.navigateFlow');
        navigate(actionClicked);
    },
 })