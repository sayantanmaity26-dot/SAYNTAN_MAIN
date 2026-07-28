({
    closeQA : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
    refreshord : function() {
     location.reload();
    }    

})