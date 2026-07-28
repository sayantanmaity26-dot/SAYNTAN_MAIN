/**
 *  @name           NCP_MassLoadController
 *  @author         Vinod Puvvada ***vinod.puvvada@accenture.com
 *  @created Date	05/19/2020
 *  @Sprint         MR1 Sprint 1, NCPSL-6894, NCPSL-6893
 *  @description    This class is server side controller for LWC 'MassLoad'  Component,which is used in TAR Order Products 'Add Trade Assets' Button 
 *  				This class is server side controller for LWC 'bulkTaskGeneratorLwc' Component, which is used in SAP Accounts 'New Task' Button on Trade Asset Related List
 */
public with sharing class NCP_MassLoadController {
    
    public static final String limit_Tag 			= ' Limit ';
    public static final String order_by_Tag 		= ' ORDER BY ';
    public static final String offset_Tag 			= ' OFFSET ';
    public static final String select_Tag 			= 'Select ';
    public static final String parentRecordId_Tag 	= '= :parentRecordId';
    public static final String from_Tag 			= ' FROM ';
    public static final String where_Tag 			= ' WHERE ';
    public static final String accId_Tag 			= '= :accId';
    public static final String position_Tag 		= 'Position__c IN:allKeys';
    public static final String selectCount_Tag 		= 'SELECT count() FROM ';
    
    /** Get Equipment Queue Id **/
    static Group dgroup = [Select Id, DeveloperName from Group where Type = 'Queue' AND DeveloperName = 'Equipment_Team_Queue' LIMIT 1];
    
    /** Get Equipment_Retire_Sell_in_Place_or_Transfer Record Type Id  **/
    static Id recTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Equipment_Retire_Sell_in_Place_or_Transfer').getRecordTypeId();
    
    /* 
     Constructor for NCP_MassLoadController
    */
    public NCP_MassLoadController() {
		  
    }

    //method returns a list of field name and field label entries to the LWC so that we can build the columns for the datatable.
    //this way we can pass in any object api name and field api names into the method and we can dynamically build out the set of 
    //columns to display to the user.
    //object and field api names are set in the lightning page builder.
    @AuraEnabled(cacheable=true)
    public static List<DataColumns> getDataColumns(String apiNames, String obj){
        List<DataColumns> columns = new List<DataColumns>();
        Schema.SObjectType convertType = Schema.getGlobalDescribe().get(obj);
        List<String> fields = apiNames.deleteWhitespace().split(',');

        for(String s: fields) {
            DataColumns d = new DataColumns();
            d.label=convertType.getDescribe().fields.getMap().get(s.trim()).getDescribe().getLabel();
            d.fieldName = s;
            columns.add(d);
        }
		return columns;
    }

    /*
      method returns a list of results given. It takes 4 parameters:
      fields: list of field api names to retrieve for each row
      obj: object api name to query
      rowsReturned: number or rows to give back. This is the number of rows shown to the user per "page"
      offsetBy: used for paging the results. 

      IMPORTANT: maximum offset limit set by the system is 2000. 
      IMPORTANT: When using offsetBy, make sure the SOQL query orders the results in a predictable manner otherwise the results shown to the user might be duplicates of what they already saw.
    */
    @AuraEnabled(cacheable=true)
    public static List<SObject> getRecords(String fields, String obj, String lookupField, String parentRecordId, Integer rowsReturned, Integer offsetBy, String orderByField){
		set<Id> existingSKus = getExistingItemSKUs(parentRecordId);
        String query;
        fields = fields.deleteWhitespace();

          /***************** Excluding SCRP Value For Position__C Field(NCPSL-14685) *******************/
        
        String excludeKeyVal= System.Label.Ownership_Status_Placeholder;
    	List<String> excludeKey=excludeKeyVal.deleteWhitespace().split(',');
        
       /*******************************************************************************************/    
        
        if(parentRecordId.startsWith('001'))
        {
            if(existingSKus!=null){
            	query = select_Tag + fields.deleteWhitespace() + from_Tag + obj + where_Tag +'ID NOT IN:existingSKus AND Position__c NOT IN :excludeKey AND ' + lookupField + parentRecordId_Tag + order_by_Tag + orderByField + limit_Tag + rowsReturned + offset_Tag + offsetBy;
                //System.debug('Query if' + query);
            }else{
            	query = select_Tag + fields.deleteWhitespace() + from_Tag + obj + where_Tag +'Position__c NOT IN :excludeKey AND ' + lookupField + parentRecordId_Tag + order_by_Tag + orderByField +limit_Tag  + rowsReturned + offset_Tag + offsetBy;
                //System.debug('Query else' + query);
            }
        }else{
            Id accId=[select id , AccountId from Order where id=:parentRecordId].AccountId;
            /* Based the Label Value the Trade Assets will be displayed in Data Table*/
            String filterkey=System.Label.Add_Trade_Assets_Button_Ownership_status;
            List<String> allKeys=filterkey.deleteWhitespace().split(',');
            if(existingSKus!=null){
            query = select_Tag + fields.deleteWhitespace() + from_Tag + obj + where_Tag +'ID NOT IN:existingSKus AND Position__c NOT IN :excludeKey AND ' + lookupField + accId_Tag + ' AND ' + position_Tag + order_by_Tag + orderByField + limit_Tag + rowsReturned + offset_Tag + offsetBy;
            }else{
            query = select_Tag + fields.deleteWhitespace() + from_Tag + obj + where_Tag + lookupField + accId_Tag + ' AND Position__c NOT IN :excludeKey AND ' + position_Tag + order_by_Tag + orderByField + limit_Tag  + rowsReturned + offset_Tag + offsetBy;
            }
        }
        return Database.query(String.escapeSingleQuotes(query));
    }

    
    /*
      get the total record count for the object so that we can determine whether there are more pages to load on the UI.
    */
    @AuraEnabled(cacheable=true)
    public static Integer getNumRecordsForObject(String obj, String lookupField, String parentRecordId){
         String query;
        /***************** Excluding SCRP Value For Position__C Field(NCPSL-14685) *******************/
        
        String excludeKeyVal= System.Label.Ownership_Status_Placeholder;
    	List<String> excludeKey=excludeKeyVal.deleteWhitespace().split(',');
        
       /*******************************************************************************************/  

        if(parentRecordId.startsWith('001')){
           
            set<Id> existingSKus = getExistingItemSKUs(parentRecordId);

			if(existingSKus!=null){
            query = selectCount_Tag + obj + where_Tag +' Position__c NOT IN :excludeKey AND ' + lookupField + parentRecordId_Tag +' AND ID NOT IN:existingSKus';
            }else{
            query = selectCount_Tag + obj + where_Tag +' Position__c NOT IN :excludeKey AND '+ lookupField + parentRecordId_Tag;
            }
            Integer count = Database.countQuery(query);
    
            return count;
        }else{
        
            set<Id> existingSKus = getExistingItemSKUs(parentRecordId);

            Id accId=[select id , AccountId from Order where id=:parentRecordId].AccountId;
            /* Based the Label Value the Trade Assets will be displayed in Data Table*/
            String filterkey=System.Label.Add_Trade_Assets_Button_Ownership_status;
            List<String> allKeys=filterkey.split(',');
            if(existingSKus!=null){
            query = selectCount_Tag + obj + where_Tag + lookupField + accId_Tag + ' AND ' + position_Tag +' AND ID NOT IN:existingSKus';
            }else{
            query = selectCount_Tag + obj + where_Tag + lookupField + accId_Tag + ' AND ' + position_Tag;
            }
            Integer count = Database.countQuery(query);
            return count;
        }
    }
       /*
      get the total record count for the object so that we can determine whether to show the No records Found Error Message or Table Window.
    */
    @AuraEnabled(cacheable=true)
    public static Boolean getNumRecordsForObjectToggle(String obj, String lookupField, String parentRecordId)
    {
         /** Call the getNumRecordsForObject Method to find Number of Records **/
        Integer rowCount = getNumRecordsForObject(obj, lookupField, parentRecordId);
        
        /** return true if row Count is Zero else false **/
        return (rowCount > 0) ? false : true;
    }
    
        /*
      get Account Name for the Order Id
    */
    @AuraEnabled(cacheable=true)
    public static String getAccountName(String parentRecordId){
        String accName;
        Id accId;
        if(parentRecordId.startsWith('001')){
            accId =(Id)parentRecordId;
        }else{
            accId = [select id , AccountId from Order where id=:parentRecordId].AccountId;
        }
        if(accId!= null){
         accName = [select id,Name from Account where id=:accId].Name;
         }
        return accName;
    }

    
     @AuraEnabled
    public static List<SObJectResult> getVenueResults(String ObjectName, String fieldName, String value,Id accId) {
        string fieldvalueNew;
        Id accountId;
        List<Account> accListnew=[Select Id,Name from Account where Id=:accId];
        fieldvalueNew =accListnew[0].Name;            
        
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        if(String.isBlank(value) ){
         for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+ from_Tag +ObjectName+' WHERE Inactive__c=false AND Account__c=:accId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }
        }
        else if(String.isNotEmpty(value)){
           for(sObject so : Database.Query('Select Id,Account__c,Inactive__c,'+fieldName+ from_Tag +ObjectName+' WHERE Inactive__c=false '+'and '+'Name'+' LIKE \'%' + value + '%\'' +' and Account__c=:accId')) {
                String fieldvalue = (String)so.get(fieldName);
                sObjectResultList.add(new SObjectResult(fieldvalue,fieldvalueNew,so.Id));
            }  
        }
        
        return sObjectResultList;
    }
    
    public class SObJectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public String recTemp;
        @AuraEnabled
        public Id recIdTemp;
        public SObJectResult(String recNameTemp, string recTempName,Id recvId) {
            recName = recNameTemp;
            recTemp = recTempName;
            recIdTemp=recvId;
        }
    }
    
    
    /** Create Tasks for the selected list of Trade Assets selected by the user. **/
     @AuraEnabled
    public static Integer addTaskRecords(List<Id> idsToAddList, String objId, String taskBuffer, Id whoIdApex, Id relAccId, String relVenId)
    {
		Integer successCount	=	0;
        List<Task> newTasks 	=	new List<Task>();
        Boolean flagCheck 		= 	false; 
        
       
        /** Get List of Asset Records which are selected by the User **/
        List<Asset> assetRecs =[SELECT Id, Manufacture_Serial_Number__c,Position__c, Nestle_Serial_Number__c, SAP_Ext_ID__c FROM Asset where id in:idsToAddList];
        
        /** Get all the Task Record Data from JSON to Map **/
        Map<String,String> recMap = (Map<String, String>) JSON.deserialize(taskBuffer,Map<String, String>.class);
        
       	flagCheck 	= dgroup.Id!=null && objId!=null && recTypeId!=null;
        
        Id recTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Equipment_Retire_Sell_in_Place_or_Transfer').getRecordTypeId();
        Decimal quotePrice;
        Date dDueDate;
        if(!String.isBlank(recMap.get('Quoted_Price__c'))){ 
             quotePrice = Decimal.valueOf(recMap.get('Quoted_Price__c')) ;
        }
        if(!String.isEmpty(recMap.get('ActivityDate'))){ 
             dDueDate = Date.valueOf(recMap.get('ActivityDate')) ;
        }
        try{  
            if(!assetRecs.isEmpty() && flagCheck)
            {
                newTasks = createTasks(assetRecs, recMap, objId, whoIdApex, relAccId, relVenId);
                
                if(!newTasks.isEmpty())
                {
                    Database.SaveResult[] srList = Database.insert(newTasks, true);
                    
                    // Return How many number of records created successfully
                    for (Database.SaveResult sr : srList) 
                    {
                        if (sr.isSuccess()) 
                        {
                            successCount++;
                        }
                        
                    }
                }
            }
            
        }catch(Exception e)
        {
            /** Call the ExceptionHandler Method to handle the exception **/
            excpetionHandler(e);
        }
       return successCount;
    }
    
    
    /** create Task Records for Each Selected Asset**/
    public static List<Task> createTasks( List<Asset> assetRecs, Map<String,String> recMap, String objId, Id whoIdApex, Id relAccId, String relVenId )
    {
        
        List<Task> newTasks 	=	new List<Task>();
        Decimal quotePrice 		= 	String.isNotBlank(recMap.get('Quoted_Price__c')) ? Decimal.valueOf(recMap.get('Quoted_Price__c')) : null ;
        Date dDueDate 			= 	Date.valueOf(recMap.get('ActivityDate'));
        
        /* Checking if the Trade Assets has other than a loan value and subtype is sell in Place */
        checkForLoanedTradeAssets(assetRecs, recMap);
        
        //create Task Records for each Asset
        for(Asset daAsset:assetRecs)
        {
            Task datask 					= 	new TasK();
            datask.Trade_Asset__c			=	daAsset.Id; 
            datask.Task_Subtype__c 			= 	recMap.get('Task_Subtype__c');
            datask.ownerId 					= 	dgroup.Id;
            datask.WhatId 					=	objId; 
            datask.RecordTypeId 			= 	recTypeId; 
            datask.Description 				=  	recMap.get('Description');     
            datask.Subject 					= 	recMap.get('Subject'); 
            datask.Status 					= 	recMap.get('Status'); 
            datask.Priority 				= 	recMap.get('Priority'); 
            datask.Work_Order_Required__c	= 	recMap.get('Work_Order_Required__c'); 
            datask.Type 					= 	'Equipment - Retire; Sell in Place; or Transfer';
            datask.Quoted_Price__c 			= 	quotePrice; 
            datask.ActivityDate 			= 	dDueDate;
            datask.Transfer_To_Venue__c 	= 	relVenId <> null ?  relVenId : null;
            datask.Transfer_To_Account__c 	= 	relAccId <> null ? relAccId : null; 
            datask.WhoId 					= 	whoIdApex <> null ? whoIdApex : null;
            newTasks.add(datask);
        }
        return newTasks;
    }
    
    /** This method will checks the Rule that Only the user can sell in Place Loaned Trade Assets **/
    public static void checkForLoanedTradeAssets( List<Asset> assetRecs, Map<String,String> recMap )
    {
        Integer count 		=	0;
        String filterkey	=	System.Label.New_Task_Button_Ownership_status;
        String fSubType 	=	'Sell in Place';
        String recSubType	= 	'';
        
        for(Asset daAsset:assetRecs)
        {
            if(daAsset.Position__c!=null && !daAsset.Position__c.equalsIgnoreCase(filterkey))
            {
                count++;
            }
        }
        
        recSubType = recMap.get('Task_Subtype__c');
        if(recSubType.containsIgnoreCase(fSubType)  &&  count>=1)
        {
            //Exception to throw for error 'You may only Sell in Place loaned Trade Assets.'
            Integer  a=1/0;
        }
	}
    
    /** This method will throws the exception as per the Parameter e **/
    public static void excpetionHandler(Exception e )
    {
        String dException	=	e.getMessage();
        String newEXp		=	'';
        
        /** This checks the exception is because of what? Validation Rule/Custom driven **/
        if(dException.containsIgnoreCase('FIELD_CUSTOM_VALIDATION_EXCEPTION'))
        {
            newEXp= dException.substringBetween('FIELD_CUSTOM_VALIDATION_EXCEPTION,', ': []');
            throw new AuraHandledException( newEXp);
        }else if(dException.containsIgnoreCase('Divide by 0'))
        {
            throw new AuraHandledException('You may only Sell in Place loaned Trade Assets.');
        }else if(dException.containsIgnoreCase('FIELD_FILTER_VALIDATION_EXCEPTION'))
        {
            newEXp= dException.substringBetween('FIELD_FILTER_VALIDATION_EXCEPTION,', ': [Transfer_To_Venue__c]');
            if(newEXp.containsIgnoreCase('Value does not exist or does not match filter criteria.'))
            {
                newEXp='Value does not exist or does not match filter criteria.: [Venue] ';
            }
            throw new AuraHandledException(newEXp);
        }else
        {
            throw new AuraHandledException( dException);
        }
    }
    
     // Adds the list of records selected by the user. 
    
    @AuraEnabled
    public static AddRecords addSelectedRecords(List<Id> idsToAddList, String objId)
    {
		Order orderRecord=[select id , AccountId,Order_Error_Log__c, Type,RecordTypeId,RecordType.DeveloperName,Pricebook2.Account_DistributionChannel_ExtID__c,Pricebook2Id from Order where id=:objId];
        set<String> skusAsset	= new set<String>();
        set<String> nullAssets	= new set<String>();
        Map<Id, Asset> assetMap = new Map<Id, Asset>();
        
		AddRecords aRecs= new AddRecords();
        
        //Get all related Pricebook Entries  
        
        for(Asset ass : [select Id, Venue__c,Product_SKU_Formula__c, Manufacture_Serial_Number__c, Nestle_Serial_Number__c FROM Asset WHERE Id IN: idsToAddList])
        {
            if(String.isNotEmpty(ass.Product_SKU_Formula__c))
            {
                assetMap.put(ass.Id, ass);
                skusAsset.add(ass.Product_SKU_Formula__c);
            }else{
                nullAssets.add(ass.Id);
            }
        }
        
        try {
            
            if(!skusAsset.isEmpty())
            { 
                // Call the Helper Method to create the Order Line Item Records
                Integer successes =  NCP_MassLoadController_Helper.processSKUsForOrderItem(skusAsset, orderRecord, assetMap, nullAssets ); 
                
                // Call getSuccessCount Method to return the number of Records created to LWC
                aRecs = getSuccessCount(successes);
                
            }else
            {
                // Throw Exception if atlest one Assets doesn't have SKU
                Integer  a=1/0;
            }
        }catch (Exception e) 
        {
            handleExceptionForAssetMethod(e);
        }
        return aRecs;
    }
    
    
   /*  To Find the Number Successfull Records 
    *  @name   getSuccessCount
    *  @param  successes  Integer Type
    */
    public static AddRecords getSuccessCount(Integer successes)
    {
        AddRecords aRecs= new AddRecords();
        
        if(successes>0)
        {
            aRecs.statusVal=true;
            aRecs.successCount = successes;
        }else{
            aRecs.statusVal=false;
            aRecs.successCount=0;
        }	
        
        return aRecs;
    }
    
    /** To Handle Exception
     *  @name   handleExceptionForAssetMethod
     *  @param  e  Exception Type
     */
    public static void handleExceptionForAssetMethod(Exception e)
    {
        String errMsg =e.getMessage();
        if(errMsg.containsIgnoreCase('Divide by 0'))
        {
            throw new AuraHandledException('Some of the Trade Assets selected do not have valid SKU numbers. Please select only Trade Assets with a value in the SKU column or contact your administrator for assistance.');
        }else
        {
            throw new AuraHandledException('Review the following errors:'+'\n'  + e.getMessage());
        }
    }
    
    
    //get the Order Items for the Order object
    public static set<Id> getExistingItemSKUs(String objId){
        set<Id> daItemsSkus = new set<Id>();
        
        if(objId.startsWith('001')){
            
            for(Account daAccount : [select id ,(SELECT Id,Trade_Asset__c  FROM Tasks where Status IN ('Open', 'In Progress')) from Account where id=:objId]){
                for(Task daItem: daAccount.Tasks ){
                    
                    daItemsSkus.add(daItem.Trade_Asset__c );
                }
            }
        }else{
            for(Order daOrder : [select id , AccountId,Order_Error_Log__c, Type,(SELECT Id, SKU__c,Trade_Asset_Name__c FROM OrderItems ) from Order where id=:objId]){
                for(OrderItem daItem: daOrder.OrderItems ){
                    daItemsSkus.add(daItem.Trade_Asset_Name__c);
                }
            }
        }
        if(!daItemsSkus.isEmpty()){
            return daItemsSkus;
        }   
        else{
            return null;
        }
    }

    //get the label for the child object
    @AuraEnabled(cacheable=true)
    public static string getChildObjectLabel(String objApiName){
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(objApiName);
        return objType.getDescribe().getLabel();
    }

   
    // inner class to be used as a wrapper. this wrapper will be what's returned to build the columns for the datatable.
    class DataColumns {
        @AuraEnabled public String label {get; set;}
        @AuraEnabled public String fieldName {get; set;}
    }
    
    // inner class to be used as a wrapper. this wrapper will be what's returned after Save Button event .
    @Testvisible 
    class AddRecords {
        @AuraEnabled public Boolean statusVal {get; set;}
        @AuraEnabled public Integer successCount {get; set;}
    }

   
}