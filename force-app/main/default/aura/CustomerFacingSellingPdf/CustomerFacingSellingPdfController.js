({
    doInit : function(component, event, helper) {
        helper.getPicklistValBrand(component, event);
        //helper.getMetaValType(component, event);
    },
    handleChange: function (component, event) {
        //alert(event.getParam('value'));
    },
    handleCancel: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
     handleCreatePdf: function(component, event, helper) {
        helper.createPdf(component);
    },
     handleCreateCsv: function(component, event, helper) {
        helper.createCsv(component);
    },
    handleBrandChange: function(component, event, helper) {
        console.log("handle brand change");
        helper.getMetaValType(component, event);
    },

    handleGenreChange: function (component, event, helper) {
        //Get the Selected values
           
        var selectedBrandValues = event.getParam("value");
        selectedBrandValues.sort(function(a,b){
            return a.toLowerCase().localeCompare(b.toLowerCase());
        });
        //alert("Handler called :" + selectedBrandValues); 
        //Update the Selected Values  
        component.set("v.selectedBrandList", selectedBrandValues);
        console.log(selectedBrandValues);
        helper.getMetaValType(component, event, selectedBrandValues);
    },

    handleTypeChange: function (component, event, helper) {
        //Get the Selected values
           
        var selectedTypeValues = event.getParam("value");
        selectedTypeValues.sort(function(a,b){
            return a.toLowerCase().localeCompare(b.toLowerCase());
       });  
        //alert("Handler called :" + selectedTypeValues); 
        //Update the Selected Values  
        component.set("v.selectedTypeList", selectedTypeValues);
        console.log(selectedTypeValues);
    },
     handleComponentEvent : function(component, event) { 

       var message = event.getParam("values"); 
    
       // set the handler attributes based on event data 
       alert('from event'+message);
       component.set("v.selectedBrand", message); 

 }
         
});