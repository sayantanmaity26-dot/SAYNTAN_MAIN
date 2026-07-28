/**
*  Custom controller for Customer Facing Selling Guide PDF saving quick action
*  @name   SellingGuidePdfExport
*  @author Cognizant
*/

public class SellingGuidePdfExport {
    
    public static string selling_guide ='Product Guide';
    @AuraEnabled
    public static String getUrl(){
        String url=URL.getSalesforceBaseUrl().getHost();
        String myDomain = url.split('\\.')[0];
        
        url='https://' + myDomain + '--' + 'c.visualforce.com'+'/apex/SellingGuidePdfGenerator?Id=';
        return url;
    }
    /* START HELPER METHODS ------------------------------------------------- */
    
    /**
*  Helper to generate file from VisualForce page as PDF.
*  @name       buildFile
*  @author     ..
*  @param      vfRef - ID of account , brand, type,include price checkbox  to generate VisualForce PDF
*  @return     Blob with contents of generated PDF
*  @since      3.0
*  @version    3.0
*/
    @testVisible
    private static Blob buildFile(Id vfRef, String brandVal, String typeVal , String imgOrPicChkboxval ) {
        /* create PageReference with URL parameters to generate PDF */
        system.debug('vfRef = ' + vfRef);
        system.debug('vfRef = ' + brandVal);
        system.debug('vfRef = ' + typeVal);
        system.debug('vfRef = ' + imgOrPicChkboxval);
        PageReference pdf = Page.SellingGuidePdfGenerator;
        pdf.getParameters().put( 'Id', vfRef );
        pdf.getParameters().put( 'brand', brandVal );
        pdf.getParameters().put( 'type', typeVal );
        pdf.getParameters().put( 'imgOrPicChkbox', imgOrPicChkboxval );
        
        System.debug('pdf = ' + pdf);
        
        /* build in a try-catch block to aid in testing */
        try {
            return pdf.getContent();
        } catch (Exception e) {
            return Blob.valueOf('Error: page not found.');
        }
    }
    
    
    /**
*  Helper to build file attachment ContentDocumentLink.
*  @name       buildFileAttachment
*  @author     ..
*  @param      file - newly created ContentVersion record
*  @param      parent - ID of Account to attach file to
*  @return     String with error from file attachment creation if failed, null otherwise
*  @since      3.0
*  @version    3.0
*/
    private static String buildFileAttachment(ContentVersion file, Id parent) {
        List<ContentVersion> newCv = [ SELECT Id, ContentDocumentId
                                      FROM ContentVersion
                                      WHERE Id = :file.Id ];
        if ( (newCv != null) && !newCv.isEmpty() ) {
            Database.SaveResult cdlResult = Database.insert( new ContentDocumentLink(
                ContentDocumentId = newCv[0].ContentDocumentId,
                LinkedEntityId = parent
            ) );
            if ( cdlResult.isSuccess() ) {
                return null;
            }
            return 'Created a new File but could not attach it to the Account';
        }
        return 'Could not find new File to build attachment';
    }
    
    
    /**
*  Helper to generate file name by comparing Account name length to max allowed.
*  @name       buildFileName
*  @author     ..
*  @param      acctName - Account name from QA Survey
*  @param      prevCount - count of previously related ContentDocument records
*  @return     String with file name based on related account and previous version count
*  @since      2.1
*  @version    3.0
*/
    private static String buildFileName(String acctName,String accSapId,Boolean representative_acc,Integer prevCount) {
        Integer maxAcctNameLen = Integer.valueOf(System.Label.Account_Name_Length_for_QA_Survery_Files);
        if(representative_acc == true){            
            return ( ( maxAcctNameLen >= acctName.length() ) ?
                    acctName : acctName.substring(0, maxAcctNameLen) ) +' '+ 'Product Guide'+'_V' + prevCount;
        }
        else{            
            return accSapId +' '+ ( ( maxAcctNameLen >= acctName.length() ) ?
                                   acctName : acctName.substring(0, maxAcctNameLen) ) +' '+ 'Product Guide'+'_V' + prevCount;
        }
        
    }
    
    
    /**
*  Helper to determine file update or not by checking the time of the most recent file.
*  @name       buildFileUpdate
*  @author     ..
*  @param      cdls - List of related ContentDocumentLinks
*  @return     ID with most recent ContentDocument if created in the past hour, null otherwise
*  @since      3.0
*  @version    3.0
*/
    private static Id buildFileUpdate(List<ContentDocumentLink> cdls, String accSapId ,String fileFormat, Boolean representative_acc,String acctName) {
        if ( (cdls != null) && (accSapId != null) && !cdls.isEmpty() ) {
            
            ContentVersion fileFormatCheck = [SELECT ContentDocumentId,CreatedDate,PathOnClient 
                                              FROM ContentVersion
                                              Where ContentDocumentId = :cdls[0].ContentDocumentId
                                              ORDER BY CreatedDate DESC Limit 1];
            
            if(representative_acc == true){ 
                return ( (cdls[0].ContentDocument.CreatedDate > System.now().addHours(-1)) 
                        && cdls[0].ContentDocument.Title.startsWith(acctName) && fileFormatCheck.PathOnClient.endsWith(fileFormat))
                    && cdls[0].ContentDocument.CreatedById == UserInfo.getUserId() ? cdls[0].ContentDocumentId : null;
            }
            else{
                return ( (cdls[0].ContentDocument.CreatedDate > System.now().addHours(-1)) 
                        && cdls[0].ContentDocument.Title.startsWith(accSapId) && fileFormatCheck.PathOnClient.endsWith(fileFormat))
                    && cdls[0].ContentDocument.CreatedById == UserInfo.getUserId() ? cdls[0].ContentDocumentId : null;
            }
        }
        return null;
    }
    Public static Integer countFiles(Id parentId , String accSapId, Boolean representative_acc,String acctName){
        List<ContentDocumentLink> cdocLink=[Select ContentDocumentId,LinkedEntityId,ContentDocument.Title,ContentDocument.CreatedById From ContentDocumentLink
                                            WHERE LinkedEntityId=:parentId and ContentDocument.Title LIKE '%Product Guide%'];
        Integer Count=0;
        for(ContentDocumentLink cdl:cdocLink){
            String titleDoc=String.valueof(cdl.ContentDocument.Title);
            if(representative_acc == true){
                if(titleDoc.startsWith(acctName)){ 
                    count=count+1;
                }
            }
            else{
                if(titleDoc.startsWith(accSapId)){ 
                    count=count+1;
                }
            }
            
        }
        return count;
    }
    
    /* END HELPER METHODS --------------------------------------------------- */
    
    /**
*  Handles creating and attaching the PDF export to the parent record.
*  @name       createPdf
*  @author     ..
*  @param      accId - account id for file creation and attachment
*  @return     String with error if the file was not created, null otherwise
*  @since      2.1
*  @version    3.0
*/
    @AuraEnabled
    public static String createPdf(String accId, String brand, String brandType , String[] imgOrPicChkbox,String fileType) {
        
        Id acc = Id.valueOf( String.escapeSingleQuotes(accId) );
        String brandVal = String.valueOf(brand);
        system.debug('brandVal from createPdf# ' + brandVal);
        String typeVal = String.valueOf(brandType);
        List<String> imgOrPicChkboxVal = imgOrPicChkbox;
        String imgPicStr = String.join( imgOrPicChkboxVal, '#' ); 
        
        System.debug('fileType : '+fileType);
        System.debug('typeVal : '+typeVal);
        System.debug('imgPicStr : '+imgPicStr);
        
        if ( Schema.Account.SObjectType == acc.getSobjectType() ) {
            /* query for Account name, SAP ID as well as related ContentDocuments to get version */
            List<Account> parent = [ SELECT Id,Name,SAP_Ext_ID__c,NCP_Representative_Account__c,(Select ContentDocumentId, ContentDocument.CreatedDate,ContentDocument.CreatedById,ContentDocument.Title From ContentDocumentLinks  where ContentDocument.Title LIKE '%Product Guide%' Order by ContentDocument.CreatedDate desc limit 1)
                                    FROM Account
                                    WHERE Id = :acc ];
            if ( (parent != null) && !parent.isEmpty() ) {
                Blob file = buildFile(parent[0].Id , brandval, typeval,imgPicStr);
                Id fileUpdate = buildFileUpdate(parent[0].ContentDocumentLinks,parent[0].SAP_Ext_ID__c,fileType,parent[0].NCP_Representative_Account__c,parent[0].Name.trim());
                Integer countOfPreviousVersions= countFiles(acc, parent[0].SAP_Ext_ID__c,parent[0].NCP_Representative_Account__c,parent[0].Name.trim());
                String fileName = buildFileName( parent[0].Name.trim(),parent[0].SAP_Ext_ID__c,parent[0].NCP_Representative_Account__c,
                                                ( countOfPreviousVersions + ( (fileUpdate == null) ? 1 : 0 ) ) );
                
                ContentVersion newFile = new ContentVersion(
                    ContentDocumentId   = fileUpdate,
                    PathOnClient        = fileName +'.pdf',
                    Title               = fileName,
                    VersionData         = file
                );
                Database.SaveResult cvResult = Database.insert(newFile);
                if ( cvResult.isSuccess() ) {
                    if ( fileUpdate == null ) {
                        return buildFileAttachment( newFile, parent[0].Id );
                    }
                    return null;
                }
                return 'Failed to create file';
            }
            return 'Could not find a Account with the passed ID';
        }
        return 'Passed ID is not for a Account record';
    }
    
 /****************************  For CSV file Creation **************************************************/
    /**
    *  Handles creating and attaching the PDF export to the parent record.
    *  @name       createPdf
    *  @author     Cognizant
    *  @param      accId - account id for file creation and attachment
    * 			   brand - selected brand from the UI
    * 			   brandType - selected type from the UI
    *  @return     String with error if the file was not created, null otherwise
    *  @Release    4.1.01 
    *  @Ticket No  NCPSL-15675
    */
    
    @AuraEnabled
    public static String createCsv(String accId, String brand, String brandType,String fileType){
        
        Id acc = Id.valueOf( String.escapeSingleQuotes(accId) );
        String brandVal = String.valueOf(brand);
        String typeVal = String.valueOf(brandType); 
        Account accDet = [ Select Id,Name,SAP_Ext_ID__c,NCP_Representative_Account__c from Account where Id =: acc];        
        
        if ( Schema.Account.SObjectType == acc.getSobjectType() ) {
            /* query for Account name, SAP ID as well as related ContentDocuments to get version */
            List<Account> parent = [ SELECT Id,Name,SAP_Ext_ID__c,NCP_Representative_Account__c,(Select ContentDocumentId, ContentDocument.CreatedDate,ContentDocument.CreatedById,ContentDocument.Title From ContentDocumentLinks  where ContentDocument.Title LIKE '%Product Guide%' Order by ContentDocument.CreatedDate desc limit 1)
                                    FROM Account
                                    WHERE Id = :acc ];
            if ( (parent != null) && !parent.isEmpty() ) {
                String file = buildFileCsv(brandval, typeval,accDet);
                Id fileUpdate = buildFileUpdate(parent[0].ContentDocumentLinks,parent[0].SAP_Ext_ID__c,fileType,parent[0].NCP_Representative_Account__c,parent[0].Name.trim());
                Integer countOfPreviousVersions= countFiles(acc, parent[0].SAP_Ext_ID__c,parent[0].NCP_Representative_Account__c,parent[0].Name.trim());
                String fileName = buildFileName( parent[0].Name.trim(),parent[0].SAP_Ext_ID__c,parent[0].NCP_Representative_Account__c,
                                                ( countOfPreviousVersions + ( (fileUpdate == null) ? 1 : 0 ) ) );
                
                ContentVersion newFile = new ContentVersion(
                    ContentDocumentId   = fileUpdate,
                    PathOnClient        = fileName +'.csv',
                    Title               = fileName,
                    VersionData         = Blob.valueOf(file)                 
                );
                Database.SaveResult cvResult = Database.insert(newFile);
                if ( cvResult.isSuccess() ) {
                    if ( fileUpdate == null ) {
                        return buildFileAttachment( newFile, parent[0].Id );
                    }
                    return null;
                }
                return 'Failed to create file';
            }
            return 'Could not find a Account with the passed ID';
        }
        return 'Passed ID is not for a Account record';
    }
    
    @testVisible
    private static String buildFileCsv(String brandParameter,String typeParameter,Account accRec) {
        
        List<String> prodRecordList = new List<String>();
        String csvFile ='';
        String lineDevider ='\n';
        String keyCol = 'Product SKU,Product Name,Product Description,Brand,Type,Item Size,Count per UOM,% Discount,Price';
        String companyDtls = System.Label.NCP_csv_product_guide_first_row;        
        String fithRowStrVal = System.Label.NCP_csv_product_guide_footer + lineDevider;
        
        String csvColumnHeader= companyDtls+lineDevider+'Customer Number,'+
            					accRec.SAP_Ext_ID__c + lineDevider +'Customer Name,'+accRec.Name +lineDevider+
            					'Created Date,' + Datetime.now().format('MM/dd/yyyy')+lineDevider+fithRowStrVal+
            				    lineDevider+keyCol+lineDevider;
        
        if(brandParameter=='' & typeParameter==''){
            
            List<PricebookEntry> qasmList=new List<PricebookEntry>();
            if(Test.isRunningTest())
            {
                qasmList = [SELECT Pricebook2Id,PriceBook2.Name,Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,
                            Product2.Item_Size__c,Product2.Count_per_UOM__c,Percent__c,UnitPrice,Product2.Sales_UoM__c,
                            Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Image__c
                            FROM PricebookEntry];
                
            }
            else{
                qasmList=[SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,
                          Product2.Item_Size__c,Product2.Count_per_UOM__c,Percent__c,UnitPrice,Product2.Sales_UoM__c,
                          Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Image__c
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
                String prodper;
                if(qasm.percent__c!=Null){
                    	prodper = qasm.percent__c+'%';
                    }else{
               			 prodper = '0.00'+'%';
                    }
                
                String prodDescription = qasm.Product2.Description !=null ? qasm.Product2.Description :' ';             
                String prodDetails = qasm.Product2.SAP_Ext_Id__c +',"'+qasm.Product2.Name+'","'+
                    prodDescription.replace('"', '')+'",'+qasm.Product2.Product_Brand__c+',"'+
                    qasm.Product2.Type__c+'",'+qasm.Product2.Item_Size__c+',"'+
                    qasm.Product2.Count_per_UOM__c+'",'+prodper+',$'+qasm.UnitPrice;      
                               
                
                prodRecordList.add(prodDetails);
            }
            csvFile = csvColumnHeader +String.join(prodRecordList,'\n');
            return csvFile;
        } 
        else{
            
            /* Convert Comma Separated String to a List */
            
            List<String> brandParameterList = brandParameter.split(',');
            List<String> typeParameterList = typeParameter.split(',');
            List<Product_Brand_Type_Mapping__mdt> productBrandTypeMdt = new List<Product_Brand_Type_Mapping__mdt>();
            Set<String> typeSet = new Set<String>();
            Set<String> brandSet = new Set<String>();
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
                'Product2.Item_Size__c,Product2.Count_per_UOM__c,Percent__c,UnitPrice,Product2.Sales_UoM__c,Product2.Image__c,'+
                'Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Brand_Type_Mapping__c'+
                ' FROM PricebookEntry'+
                ' WHERE PriceBook2.Name =: sapidAccount'+
                ' AND Product2.basket__c = false'+
                ' AND Product2.IsActive = True'+
                ' AND Product2.Product_Available__c = True'+
                ' AND IsActive = True';
            
            if(Test.isRunningTest()){
                query='SELECT Product2.Name,Product2.Description,Product2.SAP_Ext_Id__c,'+
                    'Product2.Item_Size__c,Product2.Count_per_UOM__c,Percent__c,UnitPrice,Product2.Sales_UoM__c,Product2.Image__c,'+
                    'Product2.Type__c,Product2.Product_Brand__c,Product2.IsActive,Product2.Product_Available__c,Product2.basket__c,Product2.Brand_Type_Mapping__c'+
                    ' FROM PricebookEntry'+
                    ' WHERE Product2.basket__c = false'+
                    ' AND Product2.IsActive = True'+
                    ' AND Product2.Product_Available__c = True'+
                    ' AND IsActive = True';
            }
            
            if(!brandNoTypeSet.isEmpty()){
                for(Product_Brand_Type_Mapping__mdt brandWithNoType : [Select Brand_Type_Mapping__c from Product_Brand_Type_Mapping__mdt where Product_Brand__c IN: brandNoTypeSet]){
                    typeParameterList.add(brandWithNoType.Brand_Type_Mapping__c);
                }
            }
            System.debug('typeParameterList : '+ typeParameterList);
            if(typeParameterList.size()>0 && typeParameterList[0]!='' )
            {
                query=query+' AND Product2.Brand_Type_Mapping__c=:typeParameterList ORDER BY Product2.Product_Brand__c asc,Product2.Type__c asc,Name asc';
                
            }	
            else{
                query=query+' AND Product2.Product_Brand__c IN: brandParameterList ORDER BY Product2.Product_Brand__c asc,Product2.Type__c asc,Name asc';
            }
            
            for ( PricebookEntry qasm : Database.query(query)) {
                String prodperct;
                if(qasm.percent__c!=Null){
                    	prodperct = qasm.percent__c+'%';
                    }else{
               			 prodperct = '0.00'+'%';
                    }
                
                String prodDescription = qasm.Product2.Description !=null ? qasm.Product2.Description :' ';                
                String prodDetails = qasm.Product2.SAP_Ext_Id__c +',"'+qasm.Product2.Name+'","'+
                    prodDescription.replace('"', '')+'",'+qasm.Product2.Product_Brand__c+',"'+
                    qasm.Product2.Type__c+'",'+qasm.Product2.Item_Size__c+',"'+
                    qasm.Product2.Count_per_UOM__c+'",'+prodperct+',$'+qasm.UnitPrice;                    
                
                prodRecordList.add(prodDetails);
                
            }
        }
        csvFile = csvColumnHeader +String.join(prodRecordList,'\n');
        return csvFile;
    }  
    
    
    ////////////////////////////////// Retrieveing the Picklist Values for Brand and Type Field ///////////////////////////////////////
    
    @AuraEnabled
    public static List<String> getBrands(){
        List<String> brandVal = new List<String>();
        Product_Brand_Type_Mapping__mdt[] brandTypeMapMdt = [SELECT DeveloperName, Product_Brand__c, Product_Type__c, Brand_Type_Mapping__c FROM Product_Brand_Type_Mapping__mdt ORDER BY Product_Brand__c asc];
        
        //Map<String, String> brandVal = new Map<String, String>();
        
        for (Product_Brand_Type_Mapping__mdt b: brandTypeMapMdt){
            if(!brandVal.contains(b.Product_Brand__c)){
                brandVal.add(b.Product_Brand__c);
            }
        }
        System.debug('Product Brand'+brandVal);
        return brandVal;
    }
    
    @AuraEnabled 
    public static Map<String, String> getTypes(){    
        Product_Brand_Type_Mapping__mdt[] brandType = [SELECT DeveloperName, Product_Brand__c, Product_Type__c, Brand_Type_Mapping__c FROM Product_Brand_Type_Mapping__mdt];
        Map<String, String> typeVal = new Map<String, String>();
        
        for (Product_Brand_Type_Mapping__mdt b: brandType){
            typeVal.put((String) b.DeveloperName,(String) b.Product_Type__c);
        }
        return typeVal;
    }
    
    @AuraEnabled
    public static List<String> getMetaTypes(List<String> brandList){
        Product_Brand_Type_Mapping__mdt[] brandType = [SELECT Product_Brand__c, Product_Type__c, Brand_Type_Mapping__c 
                                                       FROM Product_Brand_Type_Mapping__mdt WHERE 
                                                       Product_Brand__c in: brandList ORDER BY Brand_Type_Mapping__c asc];//Product_Brand__c
        List<String> typeList = new List<String>();
        for (Product_Brand_Type_Mapping__mdt b: brandType){
            //typeMap.put((String) b.Product_Type__c, (String) b.Brand_Type_Mapping__c);
            typeList.add(b.Brand_Type_Mapping__c);
        }
        return typeList;
    }    
}