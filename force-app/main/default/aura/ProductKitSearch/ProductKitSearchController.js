({
    doInit: function(component, event, helper) {
        helper.getKitList(component);        
    },
    searchKeyChange: function(component, event,helper) {
        var searchKey = component.find("searchKey").get("v.value");
        helper.getFilteredKit(component,searchKey);
    },
    
    handleRadioClick:function(cmp,event,helper){
       // console.log("val con = "+event.target.value);
        var selectedKit=event.target.value;
        console.log("val1 = "+event.target.value);
        helper.getKitDetails(cmp,selectedKit);
    },
  
})