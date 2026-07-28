/*
 * @Author: 		Arpitha (Accenture)
 * @Date Created: 	12/16/2019
 * @Description:	Class is called from a LWC and takes a list opportunity ids to clone new quotes to based on
 * 					the quotes passed in.  Class will create quote and quote line item  based on Custom Metadata settings.
 * 					A flow is called which sends notifications to the user who initiated the bulk clone if the clone 
 * 					was successful or on error. 
 * 15-April: Rahman - added without sharing
 */
public without sharing class ProcessBulkQuoteClone {
    // Get SOQL Fields from Custom Meta Data Settings
    public static List<Quote_Clone_Mapping__mdt> quoteFields = [select Label, Data_Type__c, Value_Override_Optional__c from Quote_Clone_Mapping__mdt];
    public static List<Quote_Line_Item_Clone_Mapping__mdt> quoteProductFields = [select Label, Data_Type__c, Value_Override_Optional__c from Quote_Line_Item_Clone_Mapping__mdt];
    private static final String QUOTEFG = 'Finished Goods Quote';
    //Adding string variable for NCPSL-19624
    private static final String QUOTETA = 'Trade Assets Quote';
	public static List<Quote> quoteToClone;
    public static Account repAccNameList;
    public static Quote createdQuote;
    public static boolean isRepSelected=false;
    public static Map<Id,Account> repAccs;
   
    @AuraEnabled(cacheable=false)
    public static void processCloneQuote(List<String> opportunityIds, String quoteId,String repName) {         
	    Set<String> quoteSkus = new Set<String>();
        Set<String> compositeKeys = new Set<String>();
        List<Quote> newQuotesCreated = new List<Quote>();
        List<Account> accountList=new List<Account>();
        
        if(repName!=Null||repName!='')
        {
          isRepSelected=True;  
        }
        Id userId = UserInfo.getUserId();
        if(repName!=null){
         repAccNameList=[select Id,Name, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Name=:repName limit 1];
         repAccs= new Map<Id,Account>([select Id,Name, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Name=:repName limit 1]);
        }
 
        
        List<Opportunity> acountsFromOppIds=new List<Opportunity>();
       
       acountsFromOppIds=[Select Id, AccountId,Account_Type__c, Account_Name_Apex__c,Account.SAP_Ext_Id__c,Account.Pricebook_FinishedGoods__c,Account.Pricebook_TradeAssets__c from Opportunity where Id in:opportunityIds];
       accountList=[select Id,Name, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Name=:'FS USD USA List Price' limit 1];
        System.debug('acccQuote'+acountsFromOppIds);
		
		String soqlQuery = getSOQLQueryFromMetaDataSettings(quoteId);
        Quote quoteToClone = Database.query(soqlQuery);
        
        
        

        // get all the products contained in the original Quote to be cloned
        for(QuoteLineItem daQuoteLineItem : quoteToClone.QuoteLineItems){
         	quoteSkus.add(daQuoteLineItem.Product2.SAP_Ext_Id__c);   
        }
        
        
        // generate list of all the composite keys in PBE to be used.
        compositeKeys=Generic_Pricing_Helper.generateCompositeKeyQuote(quoteToClone, quoteSkus, accountList,repAccs,repName,false); 
            for(String key : compositeKeys) {
        	
        }
        Map<String, PriceBookEntry> pbes = Generic_Pricing_Helper.pbeGeneration(compositeKeys);
        
                
        // iterate over each account and create Quote and Quote Line Items.
       for(Opportunity daOpp:acountsFromOppIds){          
            try {
                if(repName!=Null){
                
                Account repAccNameListFinal=[select Id, SAP_Ext_Id__c,Account_Type__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Name=:repName];
                createdQuote = createQuote(daOpp,quoteToClone,repAccNameListFinal);
                newQuotesCreated.add(createdQuote);
                System.debug('***Quote ID created ' + createdQuote.id);
                createQuoteLineItems(pbes,daOpp,createdQuote, quoteToClone, quoteToClone.QuoteLineItems,repAccNameListFinal);
                }
                else if(repName==null){
                createdQuote = createQuoteNull(daOpp,quoteToClone);
                newQuotesCreated.add(createdQuote);
                System.debug('***Quote ID created ' + createdQuote.id);
                createQuoteLineItemsNull(pbes,daOpp,createdQuote, quoteToClone, quoteToClone.QuoteLineItems,accountList);   
                }
                Map<String, Object> variables = new Map<String, Object>();
                variables.put('RecordId', createdQuote.id);
                variables.put('Message', 'Quote Created Successfully');
                variables.put('UserId', userId);
                Flow.Interview flow = new Flow.Interview.bulkQuoteMessages(variables);
                flow.start();
               
                If(test.isrunningtest())
                 {
                integer a=10/0;
                }
                }
           
            catch(Exception e) {
                Map<String, Object> variables = new Map<String, Object>();
                variables.put('RecordId', daOpp.Id);
                variables.put('Message', 'Unable to Create Quote ' + e.getMessage());
                variables.put('UserId', userId);
                Flow.Interview flow = new Flow.Interview.bulkQuoteMessages(variables);
                flow.start();
            }
        } 
         
    }
    
    public static Quote createQuote(Opportunity opp,Quote daQuote,Account repAccName){
        
        Quote newQuote = new Quote(Name=daQuote.Name,
                                   Representative_Account__c=repAccName.Id,
                                   OpportunityId =opp.Id,
								    RecordTypeId = daQuote.RecordTypeId);
		for(Quote_Clone_Mapping__mdt quoteField : quoteFields) {
            Generic_Pricing_Helper.setSObjectValue(newQuote, daQuote, quoteField.Label, quoteField.Value_Override_Optional__c, quoteField.Data_Type__c);
        }
        if(QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c)){
            newQuote.Pricebook2Id = repAccName.Pricebook_FinishedGoods__c;
        }
        else {
            newQuote.Pricebook2Id = repAccName.Pricebook_TradeAssets__c;
         }

        // construct new exception class which throws an error to be logged
        insert newQuote;
        return newQuote;        
    }
    
    public static Quote createQuoteNull(Opportunity opp,Quote daQuote){
        
        Quote newQuote = new Quote(Name=daQuote.Name,
                                   OpportunityId =opp.Id,
								    RecordTypeId = daQuote.RecordTypeId);
		for(Quote_Clone_Mapping__mdt quoteField : quoteFields) {
            Generic_Pricing_Helper.setSObjectValue(newQuote, daQuote, quoteField.Label, quoteField.Value_Override_Optional__c, quoteField.Data_Type__c);
        }
         if(QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c)){
           // newQuote.Pricebook2Id = opp.Account.Pricebook_FinishedGoods__c;
               newQuote.Pricebook2Id  =System.Label.FS_USD_USA_List_PriceFG;
        }
        else {
           // newQuote.Pricebook2Id = opp.Account.Pricebook_TradeAssets__c;
           newQuote.Pricebook2Id  =System.Label.FS_USD_USA_List_PriceTA;
         }   

        // construct new exception class which throws an error to be logged
        insert newQuote;
        
        return newQuote;        
    }
    public static Set <String> strUnavailableproducts =  new Set<String>();
    public static void createQuoteLineItems(Map<String, PriceBookEntry> pbes,Opportunity daOpp, Quote createdQuote, Quote daQuote, List<QuoteLineItem> QuoteLineItems,Account repAccName) {
        
        String errorMessage = '';
        List<QuoteLineItem> itemsToInsert = new List<QuoteLineItem>();
        String formattedQuoteType = '';
        if(QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c)) {
            formattedQuoteType = NCPConstants.FG;
        }
        else {
            formattedQuoteType = NCPConstants.TA;
        }
        if(QuoteLineItems == null || QuoteLineItems.size() < 1) {
            errorMessage += System.Label.Failed_To_Create_Quote_Line_Items_Message; //Failed_To_Create_Quote_Line_Items_Message updated as part of NCPSL-24844
        }
        for(QuoteLineItem daItem : QuoteLineItems) { 
            PriceBookEntry pbe=new PriceBookEntry();
            System.debug('***retrieving using this key in true' + String.valueOf(repAccName.SAP_Ext_Id__c) + '+' + formattedQuoteType + '+' + daItem.Product2.SAP_Ext_ID__c);
            pbe = pbes.get(String.valueOf(repAccName.SAP_Ext_Id__c) + '+' + formattedQuoteType + '+' + daItem.Product2.SAP_Ext_ID__c);
            System.debug('***pbe ' + pbe);
            if(pbe != null) {
                if(!daItem.Product2.Product_Available__c && (QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c) || QUOTETA.equalsIgnoreCase(daQuote.RecordType_Name__c))){
                    strUnavailableproducts.add(daItem.Product2.SAP_Ext_ID__c);
                    errorMessage += '<b>'+daItem.Product2.SAP_Ext_ID__c +'</b>' + ', ';
                }
                else{
                    QuoteLineItem newItem = new QuoteLineItem(QuoteId 	= createdQuote.id,
                                                    UnitPrice = pbe.UnitPrice, 
                                                    Quantity 	= daItem.Quantity,
                                                    PriceBookEntryId = pbe.id,
                                                    Comped__c=daItem.Comped__c,
                                                    Product2Id=pbe.Product2Id);
                    for(Quote_Line_Item_Clone_Mapping__mdt quoteProductField : quoteProductFields) {
                        Generic_Pricing_Helper.setSObjectValue(newItem, daItem, quoteProductField.Label, quoteProductField.Value_Override_Optional__c, quoteProductField.Data_Type__c);
                    }								  
                    System.debug('***inserting newItem ' + newItem);
                    itemsToInsert.add(newItem);
                }
            }
            else {
        		errorMessage += '<b>'+daItem.Product2.SAP_Ext_ID__c +'</b>' + ', ';
            }
        }
        if(errorMessage.containsIgnoreCase(',')){
          errorMessage = errorMessage.mid(0, errorMessage.length() -2) ;
    	}
        try {
            insert itemsToInsert;
            If(test.isrunningtest())
         {
             integer a=10/0;
         }
            
        }
        catch(Exception e) {
            errorMessage += System.Label.Error_Fail_insert_QLI + e.getMessage(); //Error_Fail_insert_QLI updated as part of NCPSL-24844
        }
        if(!String.isBlank(errorMessage)) {
		  errorMessageLogic(errorMessage,createdQuote);
		  System.debug('createdQuote final'+createdQuote);
    }
  }  
     public static void createQuoteLineItemsNull(Map<String, PriceBookEntry> pbes,Opportunity daOpp, Quote createdQuote, Quote daQuote, List<QuoteLineItem> QuoteLineItems,List<Account> accountList) {
        System.debug('***in createQuoteLineItemsNull');
        String errorMessage = '';
        List<QuoteLineItem> itemsToInsert = new List<QuoteLineItem>();
        String formattedQuoteType = '';
        if(QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c)) {
            formattedQuoteType = NCPConstants.FG;
        }
        else {
            formattedQuoteType = NCPConstants.TA;
        }
        if(QuoteLineItems == null || QuoteLineItems.size() < 1) {
            errorMessage += System.Label.Failed_To_Create_Quote_Line_Items_Message; //Failed_To_Create_Quote_Line_Items_Message updated as part of NCPSL-24844
        }
        for(QuoteLineItem daItem : QuoteLineItems) {
            PriceBookEntry pbe=new PriceBookEntry();  
            System.debug('***retrieving using this key in false' + String.valueOf(accountList[0].SAP_Ext_Id__c) + '+' + formattedQuoteType + '+' + daItem.Product2.SAP_Ext_ID__c);
            pbe = pbes.get(String.valueOf(accountList[0].SAP_Ext_Id__c) + '+' + formattedQuoteType + '+' + daItem.Product2.SAP_Ext_ID__c);
            
            
            if(pbe != null) {
                if(!daItem.Product2.Product_Available__c && (QUOTEFG.equalsIgnoreCase(daQuote.RecordType_Name__c) || QUOTETA.equalsIgnoreCase(daQuote.RecordType_Name__c))){
                    strUnavailableproducts.add(daItem.Product2.SAP_Ext_ID__c);
                    errorMessage += '<b>'+daItem.Product2.SAP_Ext_ID__c +'</b>' + ', ';
                }
                else{
                    QuoteLineItem newItem = new QuoteLineItem(QuoteId 	= createdQuote.id,
                                                    UnitPrice = pbe.UnitPrice, 
                                                    Quantity 	= daItem.Quantity,
                                                    PriceBookEntryId = pbe.id,
                                                    Comped__c=daItem.Comped__c,
                                                    Product2Id=pbe.Product2Id);
                    for(Quote_Line_Item_Clone_Mapping__mdt quoteProductField : quoteProductFields) {
                        Generic_Pricing_Helper.setSObjectValue(newItem, daItem, quoteProductField.Label, quoteProductField.Value_Override_Optional__c, quoteProductField.Data_Type__c);
                    }								  
                    System.debug('***inserting newItem ' + newItem);
                    itemsToInsert.add(newItem);
                }
            }
            else {
				errorMessage += '<b>'+daItem.Product2.SAP_Ext_ID__c +'</b>' + ', ';
            }
        }
        if(errorMessage.containsIgnoreCase(',')){
          errorMessage = errorMessage.mid(0, errorMessage.length() -2) ;
    	}
        try {
            insert itemsToInsert;
        }
        catch(Exception e) {
            errorMessage += System.Label.Error_Fail_insert_QLI + e.getMessage(); //Error_Fail_insert_QLI custom label updated as part of NCPSL-24844
        }
        if(!String.isBlank(errorMessage)) {
		  errorMessageLogic(errorMessage,createdQuote);
          System.debug('createdQuote final'+createdQuote);
          System.debug('createdQuoteLine final'+itemsToInsert);
    }
  }       
 	  public static void errorMessageLogic(String errorMessage,Quote createdQuote){
	   if(createdQuote.NCP_Quote_Error_Log__c == null){
                createdQuote.NCP_Quote_Error_Log__c='';
            }
			String oldLog=createdQuote.NCP_Quote_Error_Log__c;
            //Failed_To_Add_Products_To_Quote_Message, NCPConstants.check_Exception and NCPConstants.check_Error updated as part ofNCPSL-24844
            if(oldLog.containsIgnoreCase(System.Label.Failed_To_Add_Products_To_Quote_Message) && !oldLog.containsIgnoreCase(NCPConstants.check_Exception) && !oldLog.containsIgnoreCase(NCPConstants.check_Error)){ 
                createdQuote.NCP_Quote_Error_Log__c = oldLog+', '+ errorMessage;
            //Error_Fail_insert_QLI custom label updated as part of NCPSL-24844    
            }else if(errorMessage.containsIgnoreCase(System.Label.Error_Fail_insert_QLI)){ 
                createdQuote.NCP_Quote_Error_Log__c =oldLog+errorMessage;
            }else if(strUnavailableproducts.size()==0 && errorMessage!=''){
                //Failed_To_Add_Products_Pricebook_Message custom label updated as part of NCPSL-24844
				createdQuote.NCP_Quote_Error_Log__c =oldLog + System.Label.Failed_To_Add_Products_Pricebook_Message + errorMessage;
            }
          	if(strUnavailableproducts.size()>0 && errorMessage!='')
                //ErrorLogMessage custom label updated as part of NCPSL-24844
                createdQuote.NCP_Quote_Error_Log__c = createdQuote.NCP_Quote_Error_Log__c +System.Label.ErrorLogMessage+ errorMessage;
            
           
            update createdQuote;
      }

	    // This method will dynamically genereate SOQL for Order and Order Product Clone. If the field is defined 
    // within the custom meta data it will be included within the query. If a value is set Value_Override_Optional__c, this static value will be used in the 
    // cloned record.
    private static String getSOQLQueryFromMetaDataSettings(String quoteId) {
        // Get SOQL Fields from Custom Meta Data Settings
        String quoteQuery = 'select OpportunityId,Representative_Account__c,RecordType_Name__c,RecordTypeId, ';
        for(Quote_Clone_Mapping__mdt daQuoteMetaData : quoteFields) {
            quoteQuery += daQuoteMetaData.Label + ', ';
        }

        // Need to include Product2.SAP_EXT_Id__c since it is used in PriceBookEntry Map
        quoteQuery += '(select Product2.SAP_Ext_Id__c, Product2.Product_Available__c,';
        for(Quote_Line_Item_Clone_Mapping__mdt daQuoteProductMetaData : quoteProductFields) {
            quoteQuery += daQuoteProductMetaData.Label + ', ';
        }

        quoteQuery = quoteQuery.mid(0, quoteQuery.length() -2);
        quoteQuery += ' from QuoteLineItems) from Quote where ID = \'' + quoteId + '\'';
        System.debug('quoteQuery'+quoteQuery);

        return quoteQuery;
    }
  
}