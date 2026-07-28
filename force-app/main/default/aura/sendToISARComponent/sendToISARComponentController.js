({
    init : function (component /*,event*/) {
        var flow = component.find('Send_Account_to_ISAR');
        var inputVariables = [{name : 'recordId',type : 'String',value : component.get('v.recordId')}];
        //This section calling the flow and passing the Account Record Id.
         flow.startFlow('Send_Account_to_ISAR',inputVariables);
    },
        //This section helps in refreshing the record page to reflect the changes done in Visual Flow.
        //If in future release in Visual flow refresh option will come.
        //We need to change button action to Flow and we can delete these components.
        statusChange : function (component, event ,helper) {
            if (event.getParam('status') === 'FINISHED_SCREEN' || event.getParam('status') === 'FINISHED') {
                $A.get('e.force:closeQuickAction').fire();
                $A.get('e.force:refreshView').fire();
            } else if (event.getParam('status') === 'ERROR') {
                component.set('v.hasError', true);
            }
        }
    });
    