({
    createPdf : function(component) {
        var spinner = component.find("mySpinner");
        $A.util.removeClass(spinner, "slds-hide");
        var createPdf = component.get('c.createPdf');
        //var brandVal = component.find('brand').get('v.value');
        //var typeVal = component.find('type').get('v.value');
        var brandVal = component.get('v.selectedBrandList');
        var typeVal = component.get('v.selectedTypeList');  
        var checkBoxVal = component.find('CheckboxGroup').get('v.value');
        var fileType = component.get('v.valueRadio');
        console.log('fileType--> '+fileType);
        var brandValStr = brandVal.toString();
        var typeValStr = typeVal.toString();
        createPdf.setParams( {
            "accId"  : component.get('v.recordId'),
            "brand"	 : brandValStr,
            "brandType"	 : typeValStr,
            "imgOrPicChkbox" : checkBoxVal,
            "fileType" : fileType
        } );
        createPdf.setCallback( this, function(response) {
            if( $A.get('$Browser.formFactor') === 'TABLET'){
                var state = response.getState();
                var toast = $A.get('e.force:showToast');
                if ( state === 'SUCCESS') {
                    $A.util.addClass(spinner, "slds-hide");
                    var ret = response.getReturnValue();
                    if ( !ret ) {
                        toast.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Product Guide PDF has saved successfully under Files.',
                            'duration'  : '10000',
                            'mode'      : 'dismissible',
                            'type'      : 'success'
                        } );
                    }
                } else if ( state === 'ERROR') {
                    $A.util.addClass(spinner, "slds-hide");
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
                    $A.util.addClass(spinner, "slds-hide");
                    $A.get('e.force:closeQuickAction').fire();
                    var ret_new = response.getReturnValue();
                    if ( !ret_new ) {
                        toast_new.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Product Guide PDF has saved successfully under Files.',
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
                    $A.util.addClass(spinner, "slds-hide");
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
    },
    
    createCsv : function(component) {
        var spinner = component.find("mySpinner");
        $A.util.removeClass(spinner, "slds-hide");
        var createCsv = component.get('c.createCsv');
        var brandVal = component.get('v.selectedBrandList');
        var typeVal = component.get('v.selectedTypeList');
        var fileType = component.get('v.valueRadio');
        var brandValStr = brandVal.toString();
        var typeValStr = typeVal.toString();
        createCsv.setParams( {
            "accId"  : component.get('v.recordId'),
            "brand"	 : brandValStr,
            "brandType"	 : typeValStr,
            "fileType" : fileType
        } );
        createCsv.setCallback( this, function(response) {
            if( $A.get('$Browser.formFactor') === 'TABLET'){
                var state = response.getState();
                var toast = $A.get('e.force:showToast');
                if ( state === 'SUCCESS') {
                    $A.util.addClass(spinner, "slds-hide");
                    var ret = response.getReturnValue();
                    if ( !ret ) {
                        toast.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Product Guide in CSV format has saved successfully under Files.',
                            'duration'  : '10000',
                            'mode'      : 'dismissible',
                            'type'      : 'success'
                        } );
                    }
                } else if ( state === 'ERROR') {
                    $A.util.addClass(spinner, "slds-hide");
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
                    $A.util.addClass(spinner, "slds-hide");
                    $A.get('e.force:closeQuickAction').fire();
                    var ret_new = response.getReturnValue();
                    if ( !ret_new ) {
                        toast_new.setParams( {
                            'title'     : 'Success',
                            'message'   : 'Product Guide in CSV format has saved successfully under Files.',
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
                    $A.util.addClass(spinner, "slds-hide");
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
        $A.enqueueAction(createCsv);
    },
    
    getPicklistValBrand: function(component, event) {
        var action = component.get("c.getBrands");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var plValues = [];
                for (var i = 0; i < result.length; i++) {
                    plValues.push({
                        label: result[i],
                        value: result[i]
                    });
                }
                component.set("v.brand", plValues);
                console.log(plvalues);
            }
        });
        $A.enqueueAction(action);
    },
    getPicklistValType: function(component, event) {
        var action = component.get("c.getTypes");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var type = [];
                for(var key in result){
                    type.push({key: key, value: result[key]});
                }
                component.set("v.type", type);
            }
        });
        $A.enqueueAction(action);
    },
    
    getMetaValType: function(component, event, selectedBrandValues) {
        //var brand = String(component.find("brand").get("v.value"));
        //console.log("Brand: " + brand);
        //alert(selectedBrandValues);
        var action = component.get('c.getMetaTypes');
        action.setParams({
            'brandList' : selectedBrandValues
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var type = [];
                for (var i = 0; i < result.length; i++) {
                    type.push({
                        label: result[i],
                        value: result[i]
                    });
                }
                
                component.set("v.type", type);
                console.log(JSON.stringify(type));
            } else{
                console.log("no response");
            }
        });
        $A.enqueueAction(action);
    },
    
});