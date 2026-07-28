/** Controller for SellingGuidePdfGenerator VF page to Generate Product Selling guide.
*  @name       ExportPdfProductSellingGuide
*  @author     Cognizant
*  @since      1.0
*/
public without sharing class ExportPdfProductSellingGuide {
    
    public PricebookEntry prd                   { get;  set; }
    public List<ProductWrapper> prodWra         { get;  set; }
    public List<AccountWrapper> acctWrap        { get;  set; }
    public Account acc        					{ get;  set; }
    public Boolean imgFlag						{ get;  set; }
    
    /****************** START HELPER CLASSES *********************/
    
    /** Wrapper class to hold all field information
*  @name   ProductWrapper
*/
    public class ProductRecord {
        public String name                  { get;  set; }
        public String description           { get;  set; }
        public String sku                   { get;  set; }
        public String size                  { get;  set; }
        public String amount               	{ get;  set; } 	
        public String countPerUom           { get;  set; }
        public String uom                  	{ get;  set; }
        public String actImage				{ get;  set; }
        public String prodSize				{ get;  set; }
        public String prodAmt				{ get;  set; }
        public String discount              { get;  set; }
        
        
        public ProductRecord(String name,String description,String sku,String size,String amount,String countPerUom,String uom, String actImage,String prodSize,String prodAmt,String discount) {
            this.name = name;
            this.description = description;
            this.sku = sku;
            this.size = size;
            this.amount = amount;
            this.countPerUom = countPerUom;
            this.uom = uom;
            this.actImage =actImage;
            this.prodSize =prodSize;
            this.prodAmt =prodAmt;
            this.discount = discount;
        }
    }    
    
    public class ProductType {
        
        public String typeName              			{ get;  set; }
        public List<ProductRecord> prodRecord         	{ get;  set; }
        
        public ProductType(String typeName,List<ProductRecord> prodRecord) {
            
            this.typeName = typeName;
            this.prodRecord = prodRecord;
        }
    }    
    
    public class ProductWrapper {
        
        public String prodBrand             		{ get;  set; }
        public List<ProductType> prodtype         	{ get;  set; }
        
        public ProductWrapper(String prodBrand,List<ProductType> prodType) {
            
            this.prodBrand = prodBrand;
            this.prodType = prodType;
        }
    }
    
    public class AccountWrapper {
        public String accName                  { get;  set; }
        public String accSapId                 { get;  set; }
        
        public AccountWrapper(String accName,String accSapId){
            this.accName = accName;
            this.accSapId = accSapId;
        }
    }
    
    
    /* Helper method to get all product information.
*  @name       getFields
*  @param      fsLabel String of desired fieldset label to reference
*  @return     List<ProductWrapper> with all product information
*  @since      2.1.01
*  @version    2.1.01
*/
    
    
    @TestVisible
    public List<ProductWrapper> getFields(String brandParameter,String typeParameter,String imgOrPicChkboxval, Account accRec) {
        List<ProductWrapper> productsWrap = new List<ProductWrapper>();
        List<ProductType> prodTypeList = new List<ProductType>();
        List<ProductRecord> prodRecordList = new List<ProductRecord>();
        map<string, List<ProductRecord>> mapRecordList =  new map<string, List<ProductRecord>>();
        
        /* if the labels of the metadata records or fieldsets are changed, this logic will fail */
        
        if(brandParameter=='' & typeParameter==''){
            map<String, map<string, List<ProductRecord>>> mapProducts = new map<String, map<string, List<ProductRecord>>>();
            List<PricebookEntry> qasmList=new List<PricebookEntry>();
            if(Test.isRunningTest())
            {
                qasmList = [SELECT Pricebook2Id,PriceBook2.Name,Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,
                            Product2.Item_Size__c,Product2.Count_per_UOM__c,UnitPrice,Product2.Sales_UoM__c,
                            Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Image__c,Percent__c
                            FROM PricebookEntry];
                
            }
            else{
                qasmList=[SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,
                          Product2.Item_Size__c,Product2.Count_per_UOM__c,UnitPrice,Product2.Sales_UoM__c,
                          Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Image__c,Percent__c
                          FROM PricebookEntry
                          WHERE PriceBook2.Name =: accRec.SAP_Ext_ID__c+'FG'
                          AND Product2.basket__c = false
                          AND Product2.Product_Brand__c != null
                          AND Product2.IsActive = true
                          AND Product2.Product_Available__c = true
                          AND IsActive = true
                          ORDER BY Product2.Product_Brand__c asc, Product2.Type__c asc , Name asc];
                
            }
            for ( PricebookEntry qasm : qasmList ) {
                mapRecordList =  new map<string, List<ProductRecord>>();  
                prodRecordList = new List<ProductRecord>(); 
                
                String imageUrlForSubtractFrAll = qasm.Product2.Image__c;
                String actImgUrlFrAll;
                if(imageUrlForSubtractFrAll != Null){
                    actImgUrlFrAll = imageUrlForSubtractFrAll.substringBetween('<img src="', '"></img>');
                }
                
                String prodSizeUom = qasm.Product2.Item_Size__c+' / '+qasm.Product2.Count_per_UOM__c;
                if(qasm.Product2.Item_Size__c == Null){
                    prodSizeUom = qasm.Product2.Count_per_UOM__c; 
                }
                String prodAmt = ' | USD $'+qasm.UnitPrice;
                String prodPerct;
                    if(qasm.percent__c!=Null){
                    	prodPerct = ' %'+qasm.percent__c;
                    }else{
               			 prodPerct = ' %'+'0.00';
                    }
                
                if(imgOrPicChkboxval =='' || imgOrPicChkboxval== 'includeImage'){
                    
                    if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                        mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                        if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                            prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                        }else{
                            prodRecordList =   new List<ProductRecord>();
                        }
                    }
                    prodRecordList.add(new ProductRecord(
                        qasm.Product2.Name,	
                        qasm.Product2.Description,
                        qasm.Product2.SAP_Ext_Id__c,
                        qasm.Product2.Item_Size__c,
                        Null,
                        qasm.Product2.Count_per_UOM__c,
                        qasm.Product2.Sales_UoM__c,
                        actImgUrlFrAll,
                        prodSizeUom,
                        Null,
                        Null));
                    
                    mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                    mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                    
                } else if(imgOrPicChkboxval== 'includeImage#includeDiscount'){
                    
                    if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                        mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                        if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                            prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                        }else{
                            prodRecordList =   new List<ProductRecord>();
                        }
                    }
                    prodRecordList.add(new ProductRecord(
                        qasm.Product2.Name,	
                        qasm.Product2.Description,
                        qasm.Product2.SAP_Ext_Id__c,
                        qasm.Product2.Item_Size__c,
                        Null,
                        qasm.Product2.Count_per_UOM__c,
                        qasm.Product2.Sales_UoM__c,
                        actImgUrlFrAll,
                        prodSizeUom,
                        Null,
                        prodPerct));
                    
                    mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                    mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                    
                }else if (imgOrPicChkboxval== 'includePrice#includeImage#includeDiscount' || imgOrPicChkboxval== 'includePrice#includeDiscount'){
                    
                    if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                        mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                        if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                            prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                        }else{
                            prodRecordList =   new List<ProductRecord>();
                        }
                        
                    }
                    String unitPrice = 'USD $'+qasm.UnitPrice;
                    prodRecordList.add(new ProductRecord(
                        qasm.Product2.Name,	
                        qasm.Product2.Description,
                        qasm.Product2.SAP_Ext_Id__c,
                        qasm.Product2.Item_Size__c,
                        unitPrice,
                        qasm.Product2.Count_per_UOM__c,
                        qasm.Product2.Sales_UoM__c,
                        actImgUrlFrAll,
                        prodSizeUom,
                        prodAmt,
                        prodPerct
                        ));
                    
                    mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                    mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                }
                else  {
                    
                    if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                        mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                        if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                            prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                        }else{
                            prodRecordList =   new List<ProductRecord>();
                        }
                        
                    }
                    String unitPrice = 'USD $'+qasm.UnitPrice;
                    prodRecordList.add(new ProductRecord(
                        qasm.Product2.Name,	
                        qasm.Product2.Description,
                        qasm.Product2.SAP_Ext_Id__c,
                        qasm.Product2.Item_Size__c,
                        unitPrice,
                        qasm.Product2.Count_per_UOM__c,
                        qasm.Product2.Sales_UoM__c,
                        actImgUrlFrAll,
                        prodSizeUom,
                        prodAmt,
                        Null
                        ));
                    
                    mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                    mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                }
            }
            
            for (string key : mapProducts.keySet()) {
                List<ProductType> prodType = new List<ProductType>();
                for (string tKey : mapProducts.get(key).keySet()) {
                    prodType.add(new ProductType(tKey, mapProducts.get(key).get(tKey)));
                } 
                productsWrap.add(new ProductWrapper(key,prodType));
            } 
            return productsWrap;
        } 
        else{
            
            /* Convert Comma Separated String to a List */
            
            List<String> brandParameterList = brandParameter.split(',');
            List<String> typeParameterList = typeParameter.split(',');
            List<Product_Brand_Type_Mapping__mdt> productBrandTypeMdt = new List<Product_Brand_Type_Mapping__mdt>();
            Set<String> typeSet = new Set<String>();
            Set<String> brandSet = new Set<String>();
            map<String, map<string, List<ProductRecord>>> mapProducts = new map<String, map<string, List<ProductRecord>>>();
            Set<String> brandNoTypeSet = new Set<String>();
            
            /* get product name and Type from the custom metadata */
            
            if(typeParameterList.size()>0 && typeParameterList[0]!='' )
                productBrandTypeMdt = [Select Label, Product_Brand__c, Product_Type__c, Brand_Type_Mapping__c from Product_Brand_Type_Mapping__mdt where Brand_Type_Mapping__c IN: typeParameterList ];
            else
                productBrandTypeMdt = [Select Label, Product_Brand__c, Product_Type__c, Brand_Type_Mapping__c from Product_Brand_Type_Mapping__mdt where Product_Brand__c IN: brandParameterList];
            
            if(productBrandTypeMdt != null){
                for(Product_Brand_Type_Mapping__mdt brandTypeRec : productBrandTypeMdt){
                    typeSet.add(brandTypeRec.Product_Type__c);
                    brandSet.add(brandTypeRec.Product_Brand__c);
                }
                if(!brandSet.isEmpty()){
                    for(String brand: brandParameterList){
                        if(brandSet.contains(brand))
                            continue;
                        else
                            brandNoTypeSet.add(brand);
                    }
                }
            }
            
            /**************Adding dynamic SOQL to fect the data when Type field is null*****************/
            
            String sapidAccount=accRec.SAP_Ext_ID__c+'FG';
            List<String> queryList = new List<String>();
            
            String query='SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,'+
                'Product2.Item_Size__c,Product2.Count_per_UOM__c,UnitPrice,Product2.Sales_UoM__c,Product2.Image__c,'+
                'Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Brand_Type_Mapping__c,Percent__c'+
                ' FROM PricebookEntry'+
                ' WHERE PriceBook2.Name =: sapidAccount'+
                ' AND Product2.basket__c = false'+
                ' AND Product2.IsActive = True'+
                ' AND Product2.Product_Available__c = True'+
                ' AND IsActive = True';
            
            if(Test.isRunningTest()){
                query='SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,'+
                    'Product2.Item_Size__c,Product2.Count_per_UOM__c,UnitPrice,Product2.Sales_UoM__c,Product2.Image__c,'+
                    'Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Brand_Type_Mapping__c,Percent__c'+
                    ' FROM PricebookEntry'+
                    ' WHERE Product2.basket__c = false'+
                    ' AND Product2.IsActive = True'+
                    ' AND Product2.Product_Available__c = True'+
                    ' AND IsActive = True';
            }
            String brandOnlyquery;
            if(!brandNoTypeSet.isEmpty())
                brandOnlyquery = 'SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,'+
                'Product2.Item_Size__c,Product2.Count_per_UOM__c,UnitPrice,Product2.Sales_UoM__c,Product2.Image__c,'+
                'Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Brand_Type_Mapping__c,Percent__c'+
                ' FROM PricebookEntry'+
                ' WHERE PriceBook2.Name =: sapidAccount'+
                ' AND Product2.basket__c = false'+                                         
                ' AND Product2.Product_Brand__c IN: brandNoTypeSet'+
                ' AND Product2.IsActive = True'+
                ' AND Product_Available__c = True'+
                ' AND IsActive = True'+
                ' ORDER BY Product2.Product_Brand__c asc, Product2.Type__c asc , Name asc';
            
            if(brandOnlyquery != null) queryList.add(brandOnlyquery);
            
            if(typeParameterList.size()>0 && typeParameterList[0]!='' )
            {
                query=query+' AND Product2.Brand_Type_Mapping__c=:typeParameterList ORDER BY Product2.Product_Brand__c asc,Product2.Type__c asc,Name asc';
                
            }	
            else{
                query=query+' AND Product2.Product_Brand__c IN: brandParameterList ORDER BY Product2.Product_Brand__c asc,Product2.Type__c asc,Name asc';
            }	
            // add dynamic queries to the list
            queryList.add(query);
            
            for(String queryVal: queryList){
                
                for ( PricebookEntry qasm : Database.query(queryVal)) {
                    
                    mapRecordList =  new map<string, List<ProductRecord>>();
                    prodRecordList = new List<ProductRecord>();              
                    String imageUrlForSubtract = qasm.Product2.Image__c;
                    String actImgUrl;
                    if(imageUrlForSubtract != Null){
                        actImgUrl = imageUrlForSubtract.substringBetween('<img src="', '"></img>');
                    }
                    String prodSizeUom = qasm.Product2.Item_Size__c+' / '+qasm.Product2.Count_per_UOM__c;
                    if(qasm.Product2.Item_Size__c == Null){
                        prodSizeUom = qasm.Product2.Count_per_UOM__c; 
                    }
                    String prodAmt = ' | USD $'+qasm.UnitPrice;
                    String prodper;
                    if(qasm.percent__c!=Null){
                    	prodper = qasm.percent__c+'%';
                    }else{
               			 prodper = '0.00'+'%';
                    }
                    if( imgOrPicChkboxval =='' ||imgOrPicChkboxval== 'includeImage'){
                        
                        if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                            mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                            if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                                prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                            }else{
                                prodRecordList =   new List<ProductRecord>();
                            }
                            
                        }
                        
                        prodRecordList.add(new ProductRecord(
                            qasm.Product2.Name,	
                            qasm.Product2.Description,
                            qasm.Product2.SAP_Ext_Id__c,
                            qasm.Product2.Item_Size__c,
                            Null,
                            qasm.Product2.Count_per_UOM__c,
                            qasm.Product2.Sales_UoM__c,
                            actImgUrl,
                            prodSizeUom,
                            Null,
                            Null));
                        
                        mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                        mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                        
                    }
                    else if(imgOrPicChkboxval== 'includeImage#includeDiscount') {
                        
                        if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                            mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                            if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                                prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                            }else{
                                prodRecordList =   new List<ProductRecord>();
                            }
                            
                        }
                        
                        prodRecordList.add(new ProductRecord(
                            qasm.Product2.Name,	
                            qasm.Product2.Description,
                            qasm.Product2.SAP_Ext_Id__c,
                            qasm.Product2.Item_Size__c,
                            Null,
                            qasm.Product2.Count_per_UOM__c,
                            qasm.Product2.Sales_UoM__c,
                            actImgUrl,
                            prodSizeUom,
                            Null,
                            prodper));
                        
                        mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                        mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                        
                    }
                    else if(imgOrPicChkboxval== 'includePrice#includeDiscount' || imgOrPicChkboxval== 'includePrice#includeImage#includeDiscount'){
                        
                        if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                            mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                            if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                                prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                            }else{
                                prodRecordList =   new List<ProductRecord>();
                            }
                            
                        }
                        
                        String unitPrice = 'USD $'+qasm.UnitPrice;
                        prodRecordList.add(new ProductRecord(
                            qasm.Product2.Name,	
                            qasm.Product2.Description,
                            qasm.Product2.SAP_Ext_Id__c,
                            qasm.Product2.Item_Size__c,
                            unitPrice,
                            qasm.Product2.Count_per_UOM__c,
                            qasm.Product2.Sales_UoM__c,
                            actImgUrl,
                            prodSizeUom,
                            prodAmt,
                            prodper
                            ));
                        
                        mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                        mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                    }
                    
                else{
                        
                        if (mapProducts.containsKey(qasm.Product2.Product_Brand__c)) {
                            mapRecordList = mapProducts.get(qasm.Product2.Product_Brand__c);
                            if (mapRecordList.containsKey(qasm.Product2.Type__c)) {
                                prodRecordList = mapRecordList.get(qasm.Product2.Type__c);
                            }else{
                                prodRecordList =   new List<ProductRecord>();
                            }
                            
                        }
                        
                        String unitPrice = 'USD $'+qasm.UnitPrice;
                        prodRecordList.add(new ProductRecord(
                            qasm.Product2.Name,	
                            qasm.Product2.Description,
                            qasm.Product2.SAP_Ext_Id__c,
                            qasm.Product2.Item_Size__c,
                            unitPrice,
                            qasm.Product2.Count_per_UOM__c,
                            qasm.Product2.Sales_UoM__c,
                            actImgUrl,
                            prodSizeUom,
                            prodAmt,
                           Null
                            ));
                        
                        mapRecordList.put(qasm.Product2.Type__c, prodRecordList);
                        mapProducts.put(qasm.Product2.Product_Brand__c, mapRecordList);
                    }
                }
            }
            
            for (string key : mapProducts.keySet()) {
                List<ProductType> prodType = new List<ProductType>();
                for (string tKey : mapProducts.get(key).keySet()) {
                    prodType.add(new ProductType(tKey, mapProducts.get(key).get(tKey)));
                } 
                productsWrap.add(new ProductWrapper(key,prodType));
            }  
            return productsWrap;
        }
    }
    
    @TestVisible 
    public List<AccountWrapper> getAccountDetails(Id accId) {
        
        List<AccountWrapper> AccWrap = new List<AccountWrapper>();
        for ( Account accDet : [ Select Id,Name,SAP_Ext_ID__c from Account where Id =: accId] ) {
            
            AccWrap.add( new AccountWrapper(
                accDet.Name,	
                accDet.SAP_Ext_ID__c
            ) );
        }System.debug('After account fetch:' +AccWrap);
        return AccWrap;
    } 
    
    
    public ExportPdfProductSellingGuide() {
        Id accId = Id.valueOf( String.escapeSingleQuotes( ApexPages.currentPage().getParameters().get('Id') ) );
        String brand = String.valueOf( ApexPages.currentPage().getParameters().get('brand') ) ;
        String typeval = String.valueOf( ApexPages.currentPage().getParameters().get('type') );
        String imgOrPicChkboxval = String.valueOf( String.escapeSingleQuotes( ApexPages.currentPage().getParameters().get('imgOrPicChkbox') ) );
        system.debug('Inside constructor VF page');
        System.debug('typeval in default constructor : '+typeval);
        Account accDet = [ Select Id,Name,SAP_Ext_ID__c,NCP_Representative_Account__c from Account where Id =: accId];
        
        Boolean imgFlagChk = True;
        If (imgOrPicChkboxval == 'includePrice' || imgOrPicChkboxval =='' || imgOrPicChkboxval == 'includePrice#includeDiscount' ){
            imgFlagChk = False;
        }
        
        if ( (accId != null) && ( Schema.Account.SObjectType == accId.getSobjectType() ) ) {
            
            /* build dynamic query to retrieve values from all fields (pull Account Name manually) */
            
            this.acc = accDet;
            this.imgFlag = imgFlagChk;
            this.prodWra = getFields(brand,typeval,imgOrPicChkboxval,accDet);
            this.acctWrap=getAccountDetails(accId);
            
        }
        else {
            System.debug( '--> ERROR in ExportPdfProductSellingGuide() .. ' +
                         'ID passed in URL is not a valid Account ID' );
        }
    }
    
}