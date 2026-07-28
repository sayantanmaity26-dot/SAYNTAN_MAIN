({
    close : function() {
    var dismissAction=$A.get('e.force:closeQuickAction').fire();
    dismissAction.fire();
    }
});
