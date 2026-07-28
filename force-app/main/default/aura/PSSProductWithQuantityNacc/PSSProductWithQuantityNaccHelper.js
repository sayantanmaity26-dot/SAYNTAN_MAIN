({
    getProd : function(component, event){
        var action = component.get('c.getProd');
        var prodId = component.get('v.products');
        action.setParams({
            "prodId" :  prodId
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            var toastReference = $A.get("e.force:showToast");
            if (state === "SUCCESS") {
                var records = response.getReturnValue();
                var setProdname =[]; 
                if(records.length > 0){
                    for(let i =0;i<records.length;i++){
                        
                        let prodObj ={Id:records[i].Id,SKU:records[i].StockKeepingUnit, Name:records[i].Name,Basket:records[i].Basket__c,Quantity:''};
                        setProdname.push(prodObj);
                    } 
                }
                component.set('v.productDetails',setProdname); 
            }
            else{ // if any callback error, display error msg
                toastReference.setParams({
                    "type" : "Error",
                    "title" : "Error",
                    "message" : 'An error occurred during Initialization '+state,
                    "mode" : "sticky"
                });
                toastReference.fire();
            }
        });
        $A.enqueueAction(action);
    },
    
    assignUploadedProd : function(component,event){
        var uploadedprod = component.get('v.uploadProdWithQuantity');
        //console.log('=uploadedprod=='+uploadedprod);
        var records = JSON.parse(uploadedprod);
        //console.log('=uploadedprod=array='+uploadedprod);
        var setProdname = [];
        if(records.length>0){
            for(let i =0;i<records.length;i++){
                        
                let prodObj ={Id:records[i].ProductId,SKU:records[i].ProductSkew, Name:records[i].ProductName,Basket:records[i].Basket,Quantity:records[i].quantity};
                setProdname.push(prodObj);
            } 
            component.set('v.productDetails',setProdname);
            let setRow=[];
            let prodRecords =component.get('v.productDetails');   
            for(let i=0; i< prodRecords.length; i++){
                let isdec= (prodRecords[i].Quantity) % 1;  
                if(prodRecords[i].Quantity<=0 || isdec !=0){
                    setRow.push(prodRecords[i].Quantity);                
                }
            }
            if(setRow.length > 0){
                component.set("v.nextButtonVisible",false);
            }
            else{
                component.set("v.nextButtonVisible",true);
            }
            component.set("v.productsWithQuantity",JSON.stringify(prodRecords));
        }
        
    }
})