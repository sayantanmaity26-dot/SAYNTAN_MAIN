({
	doInit : function(component, event, helper) {
		let act = component.get('c.getAccounts');
        //Set parameter values.
        var show_details= true;
        //step 3: call back function definition
        act.setCallback(this, function(response){
           // console.log(response.getState());
            if(response.getState()){
               // console.log(response.getReturnValue());
                var arr=JSON.stringify(response.getReturnValue());
                //console.log('return value--',arr);
                component.set('v.numRecords',response.getReturnValue());
            } else {
                console.log('failed!!');
            }
        });
        
        //step 2 - push to the server queue
        $A.enqueueAction(act);
	},
    handleReset : function(component,event,helper){
        console.log("Reset--",component.get('v.reset'));
        if(!component.get('v.reset')){
            //console.log("showmodal");
            const newLocal = "Are you sure you want to clear the Territory Planning on Leads Alignment? This operation cannot be undone.";
            let resetMessage = newLocal;
            component.set('v.modalBody',resetMessage);
            component.set('v.reset', true);
            component.set('v.showConfirmDialog', true);
        }
    },
    
    handlePublish : function(component,event,helper){
        console.log("Publish--",component.get('v.publish'));
        if(!component.get('v.publish')){
            //console.log("showmodal");
            const newLocal = "Are you sure you want to change Account Ownership? This operation cannot be undone.";
            let resetMessage = newLocal;
            component.set('v.modalBody',resetMessage);
            component.set('v.publish', true);
            component.set('v.showConfirmDialog', true);
        }
    },
    
    handleConfirmDialog : function(component, event, helper) {
        component.set('v.showConfirmDialog', true);
    },
     
    handleConfirmDialogYes : function(component, event, helper) {
        //console.log('Yes');
        component.set('v.showConfirmDialog', false);
        if(component.get('v.reset')){
            helper.doReset(component,event,helper);
        } else if(component.get('v.publish')){
            helper.doPublish(component,event,helper);
        }
        component.set('v.reset', false);
        component.set('v.publish', false);
    },
     
    handleConfirmDialogNo : function(component, event, helper) {
        //console.log('No');
        component.set('v.reset', false);
        component.set('v.publish', false);
        component.set('v.showConfirmDialog', false);
    },
})