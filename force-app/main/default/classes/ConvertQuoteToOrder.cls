/*
* @Author:      Ryan Bailey (Accenture)
* @Date Created:    12/19/2019
* @Description: Class is used in the quoteToOrder.js LWC.  Class is responsible for taking
*                  a QuoteId as an input parameter and creating Order and Order Items based
*                  on information on the Quote being passed in. Custom Meta Data Type developed
*                  to dynamically select fields to clone and the option to override with default value.
* @Last Modified   9/4/2020 NCPSL- 8820 by Vinod Puvvada
*/
public without sharing class ConvertQuoteToOrder {
    static List<Convert_Quote__mdt> quoteFields = [select Label, Quote_Field_apiName__c, Order_Field_apiName__c, Order_Type__c, Data_Type__c, Value_Override_Optional__c from Convert_Quote__mdt];
    static List<Convert_QLI__mdt> QLIFields = [select Label, QLI_fieldAPI_Name__c, OLI_Field_API_Name__c, Data_Type__c, Value_Override_Optional__c from Convert_QLI__mdt];
    private static final String DATE_CONSTANT = 'Date';
    private static final String DATETIME_CONSTANT = 'DateTime';
    private static final String NUMBER_CONSTANT = 'Number';
    private static final String BOOLEAN_CONSTANT = 'Boolean';
    private static final String STRING_CONSTANT = 'String';
    //static string tapOrderMsg; Commented for NCPSL-15837
    private ConvertQuoteToOrder() {
        // empty constructor
    }

    @AuraEnabled()
    public static String convertQuote(String quoteId) {
        OrderItem daOrderItem=new OrderItem();

        // List<String> inactivePbes = new List<String>(); Commented for NCPSL-15837
        try {
            List<OrderItem> daOrderItems = new List<OrderItem>();
            String soqlQuery = getSOQLQueryFromMetaDataSettings(quoteId);
            Quote daQuote = Database.query(soqlQuery);
            //System.debug('soqlQuery::: '+soqlQuery); Commented for NCPSL-15837

            // START OF CHANGE: Removed/commented out validation for Representative_Account__c
            // As per User Story: "As NPS Sales user, I want to be able to convert FG/TA Quote with Representative Account selected into the corresponding Orders so that I can efficiently move forward with the Order without creating another Quote."
            /*
            if(daQuote.Representative_Account__c != null) {
                throw new QuoteToOrderException('A representative account cannot be present when converting.  Please clone Quote and leave representative account blank.');
            }
            */
            // END OF CHANGE

            Order daOrder = new Order(AccountId = daQuote.AccountId,
                                      EffectiveDate = Date.today(),
                                      PriceBook2Id = daQuote.PriceBook2Id,
                                      OpportunityId = daQuote.OpportunityId);
            // Set the Type for finished goods, unable to determine if type for TA Retrieval or TA Placement
            Id OrderFG_RTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_Order_Draft').getRecordTypeId();
            Id OrderTAP_RTId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get('NCP_DRAFT_TAP_ORDER').getRecordTypeId();
            if(NCPConstants.Quote_Finished_Goods.equalsIgnoreCase(daQuote.RecordType.DeveloperName)) { //Updated as a part of NCPSL-24844
                daOrder.Type = NCPConstants.Finished_Goods; //Updated as a part of NCPSL-24844
                daOrder.QuoteId =quoteId;
                daOrder.RecordTypeId =OrderFG_RTId;
                daOrder.Converted_from_Quote__c = true; //Added as part of NCPSL-11523 support October release.
            }else{
                //added becoz of request by Hannah NCPSL-3674
                daOrder.Type = NCPConstants.TA_Placement; //Updated as a part of NCPSL-24844
                daOrder.QuoteId =quoteId;
                daOrder.RecordTypeId =OrderTAP_RTId;
                daOrder.Converted_from_Quote__c = true; //Added as part of NCPSL-11523 support October release.

            }
            String daOrderType = daOrder.Type;
            //Copying the Values from Quote to Order
            for(Convert_Quote__mdt quoteField : quoteFields) {
                if(quoteField.Order_Type__c.containsIgnoreCase(daOrderType))
                    setSObjectValue(daOrder, daQuote, quoteField.Quote_Field_apiName__c, quoteField.Order_Field_apiName__c, quoteField.Value_Override_Optional__c, quoteField.Data_Type__c);
            }

            insert daOrder;

            List<String> inactivePbes = ManageQuoteWithInactivePriceBook(daQuote, daOrder, daOrderItem, daOrderItems);

            /* Commented for NCPSL-15837
            if(daOrder.Type =='TA_Placement')
            {
                if(daQuote!=null)
                    tapOrderMsg=convertQuoteToOrderHelper.findEquipmentType(daQuote,daOrder,inactivePbes);

            }
            else{
                insert daOrder;
            }

            if(daOrder.Type == 'Finished_Goods')
                inactivePbes = ManageQuoteWithInactivePriceBook(daQuote, daOrder, daOrderItem, daOrderItems);
            */
            List<Order> ordList = new List<Order>();
            ordList = [ SELECT Id, Order_Error_Log__c
                                     FROM Order
                                     WHERE Id = :daOrder.Id ];
            /* if there are any inactive entries, update the Order error log*/
            if ( (inactivePbes != null) && !inactivePbes.isEmpty() ) {
                /*ordList = [ SELECT Id, Order_Error_Log__c
                                     FROM Order
                                     WHERE Id = :daOrder.Id ];*/
                if ( (ordList != null) && !ordList.isEmpty() ) {
                                                                 //Updated as part of NCPSL-24844
                    ordList[0].Order_Error_Log__c = System.label.Error_Order_Inactive_Products +
                                                        String.join( inactivePbes, ', ' ) + NCPConstants.HTML_BREAK;
                }
                //update ordList;
            }
            if(strUnavailableproducts !=null && strUnavailableproducts.size()>0){
                if ( (ordList != null) && !ordList.isEmpty() ) {

                    if(ordList[0].Order_Error_Log__c != null){
                                                                      //Updated as part of NCPSL-24844
                        ordList[0].Order_Error_Log__c = ordList[0].Order_Error_Log__c + '<p>'+System.label.Error_Unavailable_Products +'</p>'+'<p>'+ String.join( strUnavailableproductsstr, ', ' ) +'</P>'+ NCPConstants.HTML_BREAK;
                    }
                    else
                                                              //Updated as part of NCPSL-24844
                        ordList[0].Order_Error_Log__c = '<p>'+System.label.Error_Unavailable_Products +'</p>'+'<p>' +
                        String.join( strUnavailableproductsstr, ', ' ) +'</p>' + NCPConstants.HTML_BREAK;

                }
            }
            update ordList;
            return daOrder.id;
            /* Commented for NCPSL-15837
            if(daOrder.Type == 'Finished_Goods')
                return daOrder.id;
            else{
                return tapOrderMsg;
            }
            */
        }
        catch(Exception puke) {
            String message;
            message =puke.getMessage();

            if(puke.getMessage().contains('EXCEPTION,'))
            {                   message =puke.getMessage().substringAfter('EXCEPTION,');
                message  = message.substringBefore(': []');

            }
            System.debug('*** error message ' + puke.getMessage());
            throw new AuraHandledException(message);
        }
    }
    public static Set <String> strUnavailableproducts =  new Set<String>();
    public static List<String> strUnavailableproductsstr = new List<String>();
    private static List<String> ManageQuoteWithInactivePriceBook(Quote daQuote, Order daOrder, OrderItem daOrderItem, List<OrderItem> daOrderItems){
        List<String> inactivePbes = new List<String>();
        Map<String,String> productPbookentryMap = new Map<String,String>();
        String pbId;
        If(daQuote.Quote_Type__c.Contains('Finished')){
            pbId = System.label.FS_USD_USA_List_PriceFG;
        }else if(daQuote.Quote_Type__c.Contains('Trade')){
            pbId = System.label.FS_USD_USA_List_PriceTA;
        }
        for(PricebookEntry pbe : [SELECT Id,UnitPrice,ProductCode, Account_DisChan_Product2_ExtID__c FROM Pricebookentry WHERE Pricebook2Id =:pbId LIMIT 50000]){
            if(pbe.ProductCode != null){
                productPbookentryMap.put(pbe.ProductCode,pbe.Id);
            }
        }
        for(QuoteLineItem daQLI : daQuote.QuoteLineItems) {
            /* as part of NCPSL-10433, added check for inactive price book entries */
            Boolean isOLIInsert = false;
            if ( daQLI.PricebookEntry.IsActive ) {
                /*Added if and else part for NCPSL 3424: Requirement- To retain the 'ownership status' value
                 for a Trade Asset Quote's Quote line item when converted to an Order's Orderline item*/
                if((NCPConstants.Quote_Trade_Asset.equalsIgnoreCase(daQuote.RecordType.DeveloperName))){ //Updated NCPConstants as part of NCPSL-24844
                    isOLIInsert = true;
                    daOrderItem = new OrderItem(
                        OrderId = daOrder.id,
                        PriceBookEntryId = productPbookentryMap.get(daQLI.PricebookEntry.ProductCode),//daQLI.PriceBookEntryId,
                        Usage__c=daQLI.Ownership_Status__c,
                        Bypass_Validation__c = true
                    );
                } else if(NCPConstants.Quote_Finished_Goods.equalsIgnoreCase(daQuote.RecordType.DeveloperName)){ //Updated NCPConstants as part of NCPSL-24844
                    if(daQLI.PricebookEntry.Product2.Product_Available__c){
                            isOLIInsert = true;
                            daOrderItem = new OrderItem(
                            OrderId = daOrder.id,
                            PriceBookEntryId = productPbookentryMap.get(daQLI.PricebookEntry.ProductCode),//daQLI.PriceBookEntryId
                            Bypass_Validation__c = true    
                            );
                    }
                    else {
                        strUnavailableproducts.add(daQLI.PricebookEntry.ProductCode);
                        strUnavailableproductsstr.add('<b>' + daQLI.PricebookEntry.ProductCode + '</b>');
                    }
                }
                system.debug('strUnavailableproducts.size()--'+strUnavailableproducts.size()+'==='+daOrderItem+'= isOLIInsert=='+ isOLIInsert);
                if( isOLIInsert){
                    for(Convert_QLI__mdt QLIField : QLIFields) {
                        setSObjectValue(daOrderItem, daQLI, QLIField.QLI_fieldAPI_Name__c, QLIField.OLI_Field_API_Name__c, QLIField.Value_Override_Optional__c, QLIField.Data_Type__c);
                        system.debug('==daOrderItem==='+daOrderItem); //added for NCPSL-17061
                    }
                    daOrderItems.add(daOrderItem);
                }
            } else {
                inactivePbes.add( '<b>' + daQLI.PricebookEntry.ProductCode + '</b>' );
            }
        }
        if(!daOrderItems.isEmpty())
            insert daOrderItems;
       /* for (OrderItem ord: daOrderItems){
            ord.Bypass_Validation__c=false;
        }
        Update daOrderItems; */
           

        //System.debug('daOrderItems:: '+daOrderItems); Commented for NCPSL-15837
        return inactivePbes;
    }

    // This method will dynamically genereate SOQL for Order and Order Product Clone. If the field is defined
    // within the custom meta data it will be included within the query. If a value is set Value_Override_Optional__c, this static value will be used in the
    // cloned record.
    private static String getSOQLQueryFromMetaDataSettings(String quoteId) {
        // Get SOQL Fields from Custom Meta Data Settings
        String quoteQuery = 'select RecordType.DeveloperName,AccountId, PriceBook2Id,OpportunityId,Representative_Account__c, ';
        for(Convert_Quote__mdt daQuoteMetaData : quoteFields) {
            quoteQuery += daQuoteMetaData.Quote_Field_apiName__c + ', ';
        }

        // Need to include Product2.SAP_EXT_Id__c since it is used in PriceBookEntry Map
        quoteQuery += 'Quote_Type__c , (Select PriceBookEntryId, PricebookEntry.IsActive, PricebookEntry.ProductCode, Ownership_Status__c, PricebookEntry.Product2.Product_Available__c, ';
        //quoteQuery += '(Select PriceBookEntryId, PricebookEntry.IsActive, PricebookEntry.ProductCode, Ownership_Status__c,Equipment_Type__c, '; Commented for NCPSL-15837
        for(Convert_QLI__mdt daOrderProductMetaData : QLIFields) {
            quoteQuery += daOrderProductMetaData.Label + ', ';
        }

        quoteQuery = quoteQuery.mid(0, quoteQuery.length() -2);
        quoteQuery += ' from QuoteLineItems) from Quote where ID = \'' + quoteId + '\'';

        return quoteQuery;
    }


    /* Abstract method that takes SObjects and sets the appropriate values based on custom metadata
* information being passed in.
* @newObject - SObject to have value updated
* @oldObject - SObject which contains values to be copied over if Metadata value is blank
* @quoteLabel - Quote/QLI field API name
* @orderLabel - Order/OLI field API name
* @value - value to be stored in newObject field
* @datatype - datatype of the value for translation before storing in newObject
* Modified by : Vinod Puvvada as part of NCPSL-8820
*/
    private static void setSObjectValue (SObject newObject,
                                         SObject oldObject,
                                         String quoteLabel,
                                         String orderLabel,
                                         String value,
                                         String dataType) {
                                                if(String.isBlank(value)) {
                                                    newObject.put(orderLabel, oldObject.get(quoteLabel));
                                                }
                                                else {
                                                    if(STRING_CONSTANT.equalsIgnoreCase(dataType)) {
                                                        newObject.put(orderLabel, value);
                                                    }
                                                    else if(DATE_CONSTANT.equalsIgnoreCase(dataType)) {
                                                        newObject.put(orderLabel, Date.parse(value));
                                                    }
                                                    else if(NUMBER_CONSTANT.equalsIgnoreCase(dataType)) {
                                                        newObject.put(orderLabel, Decimal.valueOf(value));
                                                    }
                                                    else if(BOOLEAN_CONSTANT.equalsIgnoreCase(dataType)) {
                                                        newObject.put(orderLabel, Boolean.valueOf(value));
                                                    }
                                                    else if(DATETIME_CONSTANT.equalsIgnoreCase(dataType)) {
                                                        newObject.put(orderLabel, DateTime.parse(value));
                                                    }
                                                }
                                                system.debug('=newObject=='+newObject); //added for NCPSL-17061
                                            }
}