({
    init : function (component /*,event*/) {
        var flow = component.find('Edit_Proforma_Record_And_Link_Records');
        var inputVariables = [{name : 'recordId',type : 'String',value : component.get('v.recordId')}];
        //This section calling the flow and passing the Proforma Record Id.
         flow.startFlow('Edit_Proforma_Record_And_Link_Records',inputVariables);
    }
})