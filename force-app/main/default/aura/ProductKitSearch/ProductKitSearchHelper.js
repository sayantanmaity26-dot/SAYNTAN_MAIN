({      
    getKitList: function(component) {
        var action = component.get('c.getKits');
        component.set('v.issearching', true);
        action.setCallback(this, function(actionResult) {
            var returnVal = actionResult.getReturnValue();
            component.set('v.kits', actionResult.getReturnValue());
            component.set('v.issearching', false);
            //console.log('returnVal' , returnVal);
            //console.log('returnVal' , returnVal[0].Id);
            this.getKitDetails(component,returnVal[0].Id);
            
        });
        $A.enqueueAction(action);
    },
    
    
    getFilteredKit:function(component, searchKey) {
        component.set('v.kitsDetails',null );
        component.set('v.condition',false);
        console.log('searchKey:::::'+searchKey);
        var action = component.get("c.findByName");
        component.set('v.issearching', true);
        action.setParams({
            "searchKey": searchKey
        });
        
        action.setCallback(this, function(a) {
            var ret=a.getReturnValue();
            
            console.log(JSON.stringify(ret));
            component.set("v.kits", a.getReturnValue());
            component.set('v.issearching', false);
            if(ret.length == 0){
                this.getKitDetails(component,null);
            }else{
                this.getKitDetails(component,ret[0].Id);
            }
            
        });
        $A.enqueueAction(action);
        
    },
    
    getKitDetails:function(component,selectedKitId)
    {
        
        var action = component.get('c.findKitDetails');
        action.setParams({
            "selectedKitId": selectedKitId
        });
        action.setCallback(this, function(actionResult) {
            var selKitDetails=actionResult.getReturnValue();
            console.log("selKitDetails: "+ selKitDetails);
            //var KitId = selKitDetails.Bucket
            if(selKitDetails.length>0){
                component.set('v.condition',true);
                component.set('v.kitsDetails',selKitDetails );
                component.set('v.KitId',selectedKitId);
                component.set('v.header','Kit Product Details:' ); 
            }
            else
            {	
                component.set('v.condition',false);
                component.set('v.kitsDetails',null );
                component.set('v.header','No search result found' ); 
            }
            
        });
        $A.enqueueAction(action);
        
    }
})