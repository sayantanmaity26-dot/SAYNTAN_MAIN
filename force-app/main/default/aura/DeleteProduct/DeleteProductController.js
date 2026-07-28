({
    quit : function(cmp, evt, hlp) {
        var navService = cmp.find("navService");
        var quotePage = {
            type        : "standard__recordPage",
            attributes  : {
                actionName  : "view",
                recordId    : cmp.get("v.pageReference").state.c__recordId
            }
        };
        navService.navigate(quotePage);
    }
},
 
 { 
     refresh: function (component, event, helper) 
     { 
         $A.get('e.force:refreshView').fire(); 
     } 
 }
 
)