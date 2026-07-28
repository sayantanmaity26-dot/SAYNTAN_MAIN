public class UploadAndValidateProductfromLEX {
    
    @AuraEnabled  public  List<fieldWrapper> validProdList{get;set;}
    @AuraEnabled  public  List<fieldWrapper> invalidProdList {get;set;}
    @AuraEnabled  public static List<fieldWrapper> allProdList {get;set;}
    public   Map<string,Product2> mapSkewProd  {get;set;}
    
    @AuraEnabled
    public static UploadAndValidateProductfromLEX insertData(String strfromlex)
    {
        system.debug('==Inside insertData==');
        allProdList = new List<fieldWrapper>();
        UploadAndValidateProductfromLEX uploadProd=new UploadAndValidateProductfromLEX();
        List<Product2> ProdListtoInsert = new List<Product2>();       
        system.debug('@@@ strfromlex = ' + strfromlex);
        Map<String,String> mapSkewToQuantity=parseJSONString(strfromlex);
        
        if(mapSkewToQuantity!=null && !mapSkewToQuantity.isEmpty())
        {           
            uploadProd=getProdDetails(mapSkewToQuantity,uploadProd);
        }
        if(mapSkewToQuantity!=null && !mapSkewToQuantity.isEmpty())
            uploadProd= validateProd(mapSkewToQuantity,uploadProd);
            allProdList.addAll(uploadProd.validProdList);
            allProdList.addAll(uploadProd.invalidProdList);
        System.debug('allProdList ---> '+ allProdList+'===uploadProd.validProdList==='+uploadProd.validProdList+'===='+uploadProd.invalidProdList);
        return uploadProd;
    }
    
    //--- Parse the JSON string
    private static Map<String,String> parseJSONString(string strtoParse)
    {
        Map<String,String> mapSkewToQuantity=new Map<String,String>();
        List<Object> fieldList = (List<Object>)JSON.deserializeUntyped(strtoParse);
        for(Object fld : fieldList){    
            Map<String,Object> data = (Map<String,Object>)fld;
            
            if(data.get('Product SKU') != null || data.get('Quantity') != null){
                mapSkewToQuantity.put(String.valueOf(data.get('Product SKU')),String.valueOf(data.get('Quantity')));
            }
        }
        system.debug('===='+mapSkewToQuantity);
        return mapSkewToQuantity;   
    }
    
    private static UploadAndValidateProductfromLEX getProdDetails(Map<String,String> mapSkewToQuantity,UploadAndValidateProductfromLEX uploadProd)
    {
        uploadProd.mapSkewProd=new Map<string,Product2>();
        uploadProd.invalidProdList=new List<fieldWrapper>();       
        List<Product2> lstProd=[SELECT Id,StockKeepingUnit,Basket__c, Name, IsActive, toLabel(Material_Type__c)
                                  FROM Product2 
                                  WHERE StockKeepingUnit IN :mapSkewToQuantity.keySet()];
        system.debug('==lstProd=='+lstProd);
        if(!lstProd.isEmpty())
        {
            for(Product2 objTempProd:lstProd)
            {
                if(!uploadProd.mapSkewProd.containsKey(objTempProd.StockKeepingUnit))
                    uploadProd.mapSkewProd.put(objTempProd.StockKeepingUnit,objTempProd);
            }
            
        }
        
        for(string strSAPId:mapSkewToQuantity.keySet())
        {
            if(!uploadProd.mapSkewProd.containsKey(strSAPId))
            {
                Product2 objInvalidProd=new Product2();
                objInvalidProd.SAP_Ext_ID__c=strSAPId;
                uploadProd.invalidProdList.add(new fieldWrapper(objInvalidProd,mapSkewToQuantity.get(strSAPId)));
            }
            
        }
        
        system.debug('invalidProdList :'+uploadProd.invalidProdList);
        return uploadProd;
    }
    
    private static UploadAndValidateProductfromLEX validateProd(Map<String,String> mapSkewToQuantity,UploadAndValidateProductfromLEX updateProd)
    {
        updateProd.validProdList=new List<fieldWrapper>();
        system.debug('==='+updateProd.mapSkewProd.keySet());
        for(string strProdSkew:updateProd.mapSkewProd.keySet())
        {
            if(updateProd.mapSkewProd.get(strProdSkew).IsActive == true && updateProd.mapSkewProd.get(strProdSkew).Material_Type__c == 'Finished Goods'){
                
                updateProd.validProdList.add(new fieldWrapper(updateProd.mapSkewProd.get(strProdSkew),mapSkewToQuantity.get(strProdSkew)));
                system.debug('=updateProd.validProdList=='+updateProd.validProdList);
            }
            else{
                updateProd.invalidProdList.add(new fieldWrapper(updateProd.mapSkewProd.get(strProdSkew),mapSkewToQuantity.get(strProdSkew)));
                system.debug('=updateProd.invalidProdList=='+updateProd.invalidProdList);
            }
        }
        return updateProd;
        
    }
    
    public class fieldWrapper {
        
        @AuraEnabled public string ProductId;
        @AuraEnabled public string ProductSkew{get;set;}
        @AuraEnabled public string ProductName{get;set;}      
        @AuraEnabled public Boolean active{get;set;}
        @AuraEnabled public String quantity;
        @AuraEnabled public Boolean Basket;
        @AuraEnabled public string MaterialType{get;set;}      
        @AuraEnabled public string prodUploadStatus{get;set;}
        
        public fieldWrapper(Product2 objProd,String quan)
        {
            this.ProductId = objProd.id;
            this.ProductSkew=objProd.StockKeepingUnit;
            this.ProductName=objProd.Name;
            this.active=objProd.IsActive;
            this.quantity = quan;
            this.Basket = objProd.Basket__c;
            this.MaterialType=objProd.Material_Type__c;
            this.prodUploadStatus= (objProd.IsActive && objProd.Material_Type__c == 'Finished Goods')?'Success':'Failure';
   
        }
    } 
    
    public class ProductSkewQuantity {
        public String prodSkew;
        public Integer quantity;
    }
}