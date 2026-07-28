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
    
    
    onButtonPressed : function(component, event, helper) {
        //Added as part of NCPSL-19403
        $A.get('e.force:refreshView').fire();
        var navEvt = $A.get("e.force:navigateToRelatedList");
        var recordId = component.get("v.recId");
		navEvt.setParams({
            /*"relatedListId" : "Orders",*/
            //Added as part of NCPSL-19403
             "relatedListId" : component.get("v.relatedListName"),
            "parentRecordId" : component.get("v.recId")
		});
		navEvt.fire(); 
		
	}
})