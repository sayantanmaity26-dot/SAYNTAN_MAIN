({
    createPdf : function(cmp) {
        var createPdf = cmp.get('c.createPdf');
        createPdf.setParams( {
            'surveyId'  : cmp.get('v.recordId')
        } );
        createPdf.setCallback( this, function(response) {
            if( $A.get('$Browser.formFactor') === 'TABLET'){
                var state = response.getState();
                var toast = $A.get('e.force:showToast');
                if ( state === 'SUCCESS') {
                    var ret = response.getReturnValue();
                    if ( !ret ) {
                        toast.setParams( {
                            'title'     : 'Success',
                            'message'   : 'QA Survey PDF has saved successfully under Files.',
                            'duration'  : '10000',
                            'mode'      : 'dismissible',
                            'type'      : 'success'
                        } );
                    }
                } else if ( state === 'ERROR') {
                    toast.setParams( {
                        'title'     : 'Error',
                        'message'   : 'Something went wrong - please, try again',
                        'type'      : 'error'
                    } );
                }
                toast.fire();
                window.setTimeout(
                    $A.getCallback(function() {
                        window.location.reload();
                    }), 3000
                );

            }
            if( $A.get('$Browser.formFactor') !== 'TABLET'){
                var state_new = response.getState();
                var toast_new = $A.get('e.force:showToast');
                if ( state_new === 'SUCCESS') {
                    $A.get('e.force:closeQuickAction').fire();
                    var ret_new = response.getReturnValue();
                    if ( !ret_new ) {
                        toast_new.setParams( {
                            'title'     : 'Success',
                            'message'   : 'QA Survey PDF has saved successfully under Files.',
                            'type'      : 'success'
                        } );
                    } else {
                        toast_new.setParams( {
                            'title'     : 'An error occurred',
                            'message'   : ret_new,
                            'type'      : 'error'
                        } );
                    }
                } else if ( state_new === 'ERROR') {
                    toast_new.setParams( {
                        'title'     : 'Error',
                        'message'   : 'Something went wrong - please, try again',
                        'type'      : 'error'
                    } );
                }
                toast_new.fire();
                $A.get('e.force:refreshView').fire();
            }
        } );
        $A.enqueueAction(createPdf);
    }
});

