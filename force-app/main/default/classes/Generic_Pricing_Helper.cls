public without sharing class Generic_Pricing_Helper {
  public static  NCP_Order_Quote_Type_Aggregator__mdt configuredTypes;
  public static final NCP_Order_Quote_Type_Aggregator__mdt configuredTypes_quote=[SELECT Id, DeveloperName, MasterLabel, FG_Record_Type__c, TA_Record_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Quote_Item_Services_Class'];
  static List<Clone_Order_Product__mdt> orderProductFields = [select Label, Data_Type__c, Value_Override_Optional__c from Clone_Order_Product__mdt];
    private static final String DATE_CONSTANT = 'Date';
    private static final String DATETIME_CONSTANT = 'DateTime';
    private static final String NUMBER_CONSTANT = 'Number';
    private static final String BOOLEAN_CONSTANT = 'Boolean';
    private static final String STRING_CONSTANT = 'String';
    public static List<Quote_Line_Item_Clone_Mapping__mdt> quoteProductFields = [select Label, Data_Type__c, Value_Override_Optional__c from Quote_Line_Item_Clone_Mapping__mdt];
    public static Set<String> compositeKeyQuote;
    public static String compositeKeyString = null;
	public Generic_Pricing_Helper() {

    }
    public static Map<String, PriceBookEntry> pbeGeneration(Set<String> compositeKeys){
        Map<String, PriceBookEntry> pbes = new Map<String, PriceBookEntry>();        
        for(PriceBookEntry pbe : [select Id,UnitPrice, Account_DisChan_Product2_ExtID__c,Product2Id from PriceBookEntry where Account_DisChan_Product2_ExtID__c in :compositeKeys and IsActive = true]){
            pbes.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);
        }
        System.debug('***pbes ' + pbes);       
        return pbes;
    }
       
        // Method used to generating list of composite keys to be used to select INDEXED pricebook entry fields
        public static Set<String> generateCompositeKey(String orderType, Set<String> orderSkus, List<Account> accountsList,Boolean isBasketTrue) {
           
            String compositeKey = null;
            Set<String> compositeKeys = new Set<String>();
            if(isBasketTrue==false) {
                configuredTypes=[SELECT Id, DeveloperName, MasterLabel, FG_Type__c, TA_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Process_BulkOrder_Clone'];
            }
            else if(isBasketTrue==true){
                 configuredTypes=[SELECT Id, DeveloperName, MasterLabel, FG_Type__c, TA_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt where DeveloperName='Order_Item_Services_Class'];
                }
                for(Account daAccount : accountsList) {
                    system.debug('<<daAccount>>'+daAccount);
                for(String sku : orderSkus) {
                    system.debug('configuredTypes.FG_Type__c'+configuredTypes.FG_Type__c);
                    system.debug('OrderType'+OrderType);
                    if(configuredTypes.FG_Type__c.containsIgnoreCase(OrderType)) {
                        compositeKey = daAccount.SAP_Ext_Id__c + '+' + 'FG' + '+' + sku;
                    }
                    else if(configuredTypes.TA_Type__c.containsIgnoreCase(OrderType)){
                        compositeKey = daAccount.SAP_Ext_Id__c + '+' + 'TA' + '+' + sku;
                    }
                    compositeKeys.add(compositeKey);
                }
                }
            system.debug('<<compositeKeys>>'+compositeKeys);
            return compositeKeys;
        }
      // public static Set<String> generateCompositeKeyQuote(Quote quote, Set<String> quoteSkus, List<Opportunity> acountsFromOppIds,Map<Id,Account> repsAccounts,string repName,Boolean isQuoteBasket) {
      public static Set<String> generateCompositeKeyQuote(Quote quote, Set<String> quoteSkus, List<Account> accountsList,Map<Id,Account> repsAccounts,string repName,Boolean isQuoteBasket) {

        Set<String> compositeKeys = new Set<String>();
        if((quote.Representative_Account__c == null && isQuoteBasket==true) ||(repName==null && isQuoteBasket==false) ){
            system.debug('inside quote non represent## ');
			//compositeKeyQuote=QuoteCompositeRepresentative(acountsFromOppIds,quote,quoteSkus);
			compositeKeyQuote=QuoteCompositeRepresentative(accountsList,quote,quoteSkus);
        }
        else if((quote.Representative_Account__c !=null && isQuoteBasket==true)){
            system.debug('inside quote represent## ');
			compositeKeyQuote=basketQuoteCompositeRepresentative(quote,quoteSkus,repsAccounts);
            
        }
        else if(repName!=null && isQuoteBasket==false && repsAccounts!=null){
               List<Account> accList=new List<Account>();
               accList = repsAccounts.values();
			   compositeKeyQuote=CloneQuoteCompositeRepresentative(quote,quoteSkus,repsAccounts,accList);
        }
        system.debug('compositeKeys quote##'+compositeKeyQuote);
        return compositeKeyQuote;
    }
	//public static Set<String> QuoteCompositeRepresentative(List<Opportunity> acountsFromOppIds,Quote quote,Set<String> quoteSkus){
    public static Set<String> QuoteCompositeRepresentative(List<Account> accountsList,Quote quote,Set<String> quoteSkus){

	    Set<String> compositeKeys = new Set<String>();   
       /* for(Opportunity daOpp : acountsFromOppIds) {
            for(String sku : quoteSkus) {
                if(configuredTypes_quote.FG_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString = daOpp.Account.SAP_Ext_Id__c + '+' + 'FG' + '+' + sku;
                }
                else if(configuredTypes_quote.TA_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString = daOpp.Account.SAP_Ext_Id__c + '+' + 'TA' + '+' + sku;
                }
                system.debug('compositeKeys#########3'+compositeKeyString);
                system.debug('compositeKeys#########f'+compositeKeys);
                compositeKeys.add(compositeKeyString);
            }
        }*/
        for(Account daAccount : accountsList)  {
            for(String sku : quoteSkus) {
                if(configuredTypes_quote.FG_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString = daAccount.SAP_Ext_Id__c + '+' + 'FG' + '+' + sku;
                }
                else if(configuredTypes_quote.TA_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString = daAccount.SAP_Ext_Id__c + '+' + 'TA' + '+' + sku;
                }
                system.debug('compositeKeys#########3'+compositeKeyString);
                system.debug('compositeKeys#########f'+compositeKeys);
                compositeKeys.add(compositeKeyString);
            }
        }
		  return compositeKeys;
	}
	
	public static Set<String> basketQuoteCompositeRepresentative(Quote quote,Set<String> quoteSkus,Map<Id,Account> repsAccounts){
	    system.debug('basketQuoteCompositeRepresentative');
        Set<String> compositeKeys = new Set<String>();   
        for(String sku : quoteSkus) {
           
                if(configuredTypes_quote.FG_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString =repsAccounts.get(quote.Representative_Account__c).SAP_Ext_Id__c + '+' + 'FG' + '+' + sku;
                }
                else if(configuredTypes_quote.TA_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)){
                    compositeKeyString =repsAccounts.get(quote.Representative_Account__c).SAP_Ext_Id__c+ '+' + 'TA' + '+' + sku;
                }               
                compositeKeys.add(compositeKeyString);
            }
			return compositeKeys;
	}
	
	public static Set<String> CloneQuoteCompositeRepresentative(Quote quote,Set<String> quoteSkus,Map<Id,Account> repsAccounts,List<Account> accList){
	    Set<String> compositeKeys = new Set<String>(); 
        for(String sku : quoteSkus) {
           
                if(configuredTypes_quote.FG_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)) {
                    compositeKeyString =repsAccounts.get(accList[0].Id).SAP_Ext_Id__c + '+' + 'FG' + '+' + sku;
                }
                else if(configuredTypes_quote.TA_Record_Type__c.containsIgnoreCase(quote.RecordType_Name__c)){
                    compositeKeyString =repsAccounts.get(accList[0].Id).SAP_Ext_Id__c+ '+' + 'TA' + '+' + sku;
                }               
                compositeKeys.add(compositeKeyString);
          }
		  return compositeKeys;
	}
        /* Abstract method that takes SObjects and sets the appropriate values based on custom metadata
     * information being passed in.
     * @newObject - SObject to have value updated
     * @oldObject - SObject which contains values to be copied over if Metadata value is blank
     * @label - object field API name
     * @value - value to be stored in newObject field
     * @datatype - datatype of the value for translation before storing in newObject
     */
       public static void setSObjectValue (SObject newObject, 
                                            SObject oldObject, 
                                            String label, 
                                            String value,
                                            String dataType) {
        if(String.isBlank(value)) {
            system.debug('inside newobjectif');
            newObject.put(label, oldObject.get(label));
            system.debug('newObject'+newObject);
        }
        else {
            if(STRING_CONSTANT.equalsIgnoreCase(dataType)) {
                newObject.put(label, value);
            }
            else if(DATE_CONSTANT.equalsIgnoreCase(dataType)) {
                newObject.put(label, Date.parse(value));
            }
            else if(NUMBER_CONSTANT.equalsIgnoreCase(dataType)) {
                newObject.put(label, Decimal.valueOf(value));
            }
            else if(BOOLEAN_CONSTANT.equalsIgnoreCase(dataType)) {
                newObject.put(label, Boolean.valueOf(value));
            }
            else if(DATETIME_CONSTANT.equalsIgnoreCase(dataType)) {
                newObject.put(label, DateTime.parse(value));
            }
        }
    }     
}