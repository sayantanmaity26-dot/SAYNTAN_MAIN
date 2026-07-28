({
	doReset : function(component,event,helper) {
		let action = component.get('c.resetAccountAlingmentPublish');
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log(state);
                 this.showToast("success","Success","The Publish Job has been successfully initiated.");
            }
        });
        $A.enqueueAction(action);
	},
    
    doPublish : function(component,event,helper) {
		let action = component.get('c.callingBatchclass');
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS") {
                this.showToast("success","Success","The Publish Job has been successfully initiated.");
            }
        });
        $A.enqueueAction(action);
	},
    
    showToast : function(type,title,message){
    	var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "type": type,
                    "title": title,
                    "message": message
                });
        toastEvent.fire();
	}
})