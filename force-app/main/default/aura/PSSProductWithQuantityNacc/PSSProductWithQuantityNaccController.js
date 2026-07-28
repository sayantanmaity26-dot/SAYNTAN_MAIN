({
    doInit: function(cmp, event, helper){
        var availableActions = cmp.get('v.availableActions');
        for (var i = 0; i < availableActions.length; i++) {
            if (availableActions[i] == "PAUSE") {
                cmp.set("v.canPause", true);
            } else if (availableActions[i] == "BACK") {
                cmp.set("v.canBack", true);
            } else if (availableActions[i] == "NEXT") {
                cmp.set("v.canNext", true);
            } else if (availableActions[i] == "FINISH") {
                cmp.set("v.canFinish", true);
            }
        }
        console.log('=v.products='+typeof(cmp.get('v.products')));
        console.log('=v.uploadProdWithQuantity='+cmp.get('v.uploadProdWithQuantity'));
        var searchProd = cmp.get('v.products');
        
        var uploadedProd = cmp.get('v.uploadProdWithQuantity');
        if(typeof searchProd === 'undefined' && uploadedProd!='undefined') // Upload Product Scenario
           helper.assignUploadedProd(cmp,event);
        //if(Array.isArray(searchProd))
        if(typeof searchProd != 'undefined')
            helper.getProd(cmp,event);
    },
    
    onButtonPressed: function(cmp, event, helper) {
        // Figure out which action was called
        var actionClicked = event.getSource().getLocalId();
        // Fire that action
        var navigate = cmp.get('v.navigateFlow');
        navigate(actionClicked);
    },
    
    ////////////////// Above code is For Flow button in Footer ///////////////////////
    
    onQntyChange: function (cmp, event,helper) {        
        let setRow=[];
        let prodRecords =cmp.get('v.productDetails');   
        for(let i=0; i< prodRecords.length; i++){
            let isdec= (prodRecords[i].Quantity) % 1;  
            if(prodRecords[i].Quantity<=0 || isdec !=0){
                setRow.push(prodRecords[i].Quantity);                
            }
        }
        if(setRow.length > 0){
            cmp.set("v.nextButtonVisible",false);
        }
        else{
            cmp.set("v.nextButtonVisible",true);
        }
        cmp.set("v.productsWithQuantity",JSON.stringify(prodRecords));
    }
})