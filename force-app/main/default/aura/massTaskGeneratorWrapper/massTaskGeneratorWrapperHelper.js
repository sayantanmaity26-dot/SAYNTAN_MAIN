({
    // This function will redirects to Account's Record Page
    handleNavigation : function(cmp)
    {
        var navService = cmp.find('navService');
        var acctPage = {
            type        : 'standard__recordPage',
            attributes  : {
                actionName  : 'view',
                recordId    : cmp.get('v.pageReference').state.c__recordId,
            }

        };

        navService.navigate(acctPage);
    },

})
