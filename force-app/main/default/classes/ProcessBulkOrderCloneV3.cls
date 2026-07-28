/*
 * @Author: 		Ryan Bailey (Accenture)
 * @Date Created: 	11/27/2019
 * @Description:	Class is called from a LWC and takes a list account ids to clone new orders to based on
 * 					the Order passed in.  Class will create Order and Order Products based on Custom Metadata settings.
 * 					A flow is called which sends notifications to the user who initiated the bulk clone if the clone 
 * 					was successful or on error. 
 */
public without sharing class ProcessBulkOrderCloneV3 {
    
    // Get SOQL Fields from Custom Meta Data Settings
    static List<Clone_Order__mdt> orderFields = [select Label, Data_Type__c, Value_Override_Optional__c from Clone_Order__mdt];
    static List<Clone_Order_Product__mdt> orderProductFields = [select Label, Data_Type__c, Value_Override_Optional__c from Clone_Order_Product__mdt];
           
    @AuraEnabled()
    public static void processClone(List<String> accountIds, String orderId) {
        Set<String> orderSkus = new Set<String>();
        Set<String> compositeKeys = new Set<String>();
        List<Order> newOrdersCreated = new List<Order>();
        Id userId = UserInfo.getUserId();
        System.debug('=orderFields===='+orderFields+'====orderProductFields'+orderProductFields);
        
        // get the list of accounts to have newly cloned orders
        List<Account> accounts = [Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Id in :accountIds];
        System.debug('***List of Accounts to add orders ' + accounts);
        
        String soqlQuery = getSOQLQueryFromMetaDataSettings(orderId);
        Order orderToClone = Database.query(soqlQuery);
        System.debug('***Order to Clone' + orderToClone);
        
        // get all the products contained in the original order to be cloned
        for(OrderItem daOrderItem : orderToClone.OrderItems){
         	orderSkus.add(daOrderItem.Product2.SAP_Ext_Id__c);   
        }
        System.debug('***orderSkus ' + orderSkus);
        
        //Query representative list price to form composite key instead of account based key
        List<account> listPriceRepAccount =  [Select Id, SAP_Ext_Id__c, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c from Account where Name ='FS USD USA List Price' LIMIT 1];//:System.label.FS_USD_USA_List_Price

        // generate list of all the composite keys in PBE to be used.
        compositeKeys = Generic_Pricing_Helper.generateCompositeKey(orderToClone.Type, orderSkus,listPriceRepAccount,false);//accounts
        for(String key : compositeKeys) {
        	System.debug('***composite key' + key);
        }

        Map<String, PriceBookEntry> pbes = Generic_Pricing_Helper.pbeGeneration(compositeKeys);
        System.debug('***keys ' + pbes.keySet());
        
        
        // iterate over each account and create Order and Order Line Items.
        for(Account daAccount : accounts) {
            try {
                Order createdOrder = createOrder(daAccount, orderToClone);
                newOrdersCreated.add(createdOrder);
                System.debug('***Order ID created ' + createdOrder.id);
                createOrderLineItems(pbes, listPriceRepAccount[0], createdOrder, orderToClone, orderToClone.OrderItems);
                Map<String, Object> variables = new Map<String, Object>();
                variables.put('RecordId', createdOrder.id);
                variables.put('Message', 'Order Created Successfully');
                variables.put('UserId', userId);
                Flow.Interview flow = new Flow.Interview.bulkOrderMessages(variables);
                flow.start();
            }
            catch(Exception e) {
                System.debug('*** Exception is ' + e.getMessage());
                Map<String, Object> variables = new Map<String, Object>();
                variables.put('RecordId', daAccount.Id);
                variables.put('Message', 'Unable to Create Order for Account ' + daAccount.SAP_Ext_Id__c + ': ' + e.getMessage());
                variables.put('UserId', userId);
                Flow.Interview flow = new Flow.Interview.bulkOrderMessages(variables);
                flow.start();
            }
        }
    }
    
    public static Order createOrder(Account account, Order daOrder){
        System.debug('*** in createOrder');
        
        Order newOrder = new Order(AccountId = account.id, EffectiveDate = Date.today());
        for(Clone_Order__mdt orderField : orderFields) {
            Generic_Pricing_Helper.setSObjectValue(newOrder, daOrder, orderField.Label, orderField.Value_Override_Optional__c, orderField.Data_Type__c);
        }
        
        /* use order type aggregator to manage multiple types for each price book */
        List<NCP_Order_Quote_Type_Aggregator__mdt > ootaList = [ SELECT DeveloperName, FG_Type__c
                                                                   FROM NCP_Order_Quote_Type_Aggregator__mdt
                                                                  WHERE DeveloperName = :'Finished_Goods' ];
        /* if any failures in retrieving custom metadata or missing values, defaults to TA price book */
        if ( (ootaList != null) && !ootaList.isEmpty() && String.isNotBlank(ootaList[0].FG_Type__c) &&
                ootaList[0].FG_Type__c.containsIgnoreCase(daOrder.Type) ) {
            newOrder.Pricebook2Id = System.label.FS_USD_USA_List_PriceFG;//account.Pricebook_FinishedGoods__c;
        }
        else {
            newOrder.Pricebook2Id = System.label.FS_USD_USA_List_PriceTA;//account.Pricebook_TradeAssets__c;
        }
        Map<Id, Id> ordRecTypeMap = new Map<Id, Id>();
        for(NCP_Order_Record_Type_Mapping__mdt orrecordtype : [SELECT Draft_Record_Type__c, Submitted_Record_Type__c
                                                               FROM NCP_Order_Record_Type_Mapping__mdt]){
            Id draftRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(orrecordtype.Draft_Record_Type__c).getRecordTypeId();
            Id submittedRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(orrecordtype.Submitted_Record_Type__c).getRecordTypeId();                                                            
            if ( (draftRecTypeId != null) && (submittedRecTypeId != null) ) {
                ordRecTypeMap.put( submittedRecTypeId, draftRecTypeId );       
            }                                                                                     
         }

         if ( ordRecTypeMap.keySet().contains(daOrder.RecordTypeId) ) {
             /* the current order is submitted */
             newOrder.RecordTypeId = ordRecTypeMap.get(daOrder.RecordTypeId);
             newOrder.Cloned__c = true;
         } else {
             newOrder.RecordTypeId = daOrder.RecordTypeId;
             newOrder.Cloned__c = true;
         }

        // construct new exception class which throws an error to be logged
        system.debug('newOrder'+newOrder);
        insert newOrder;
        return newOrder;        
    }
    public static Set <String> strUnavailableproducts =  new Set<String>();
    public static void createOrderLineItems(Map<String, PriceBookEntry> pbes, Account daAccount, Order createdOrder, Order daOrder, List<OrderItem> orderItems) {
        System.debug('***in createOrderLineItems');
        String errorMessage = '';
        List<OrderItem> itemsToInsert = new List<OrderItem>();
        String formattedOrderType = '';
        //added constant as a part of NCPSL 24844
        if(NCPConstants.Finished_Goods.equalsIgnoreCase(daOrder.Type)) {
            //as part of NCPSL 24844 we replace FG to Variable
            formattedOrderType = NCPConstants.FG;
        }
        else {
            //as part of NCPSL 24844 we replace TA to Variable
            formattedOrderType = NCPConstants.TA;
        }
        // this should not happen but just in case.
        if(orderItems == null || orderItems.size() < 1) {
            errorMessage += '<p>'+ System.Label.Failed_to_create_Line_Items +'</p>'; //added as a part of NCPSL 24844
        } 
        for(OrderItem daItem : orderItems) {
            System.debug('***retrieving using this key ' + String.valueOf(daAccount.SAP_Ext_Id__c) + '+' + formattedOrderType + '+' + daItem.Product2.SAP_Ext_ID__c);
            PriceBookEntry pbe = pbes.get(String.valueOf(daAccount.SAP_Ext_Id__c) + '+' + formattedOrderType + '+' + daItem.Product2.SAP_Ext_ID__c);
            System.debug('***pbe ' + pbe);
            
            if(pbe != null) {
                // as part of NCPSL 24844 we replace finishgoods string to ncpconstants variable
                if(!daItem.Product2.Product_Available__c && NCPConstants.Finished_Goods.equalsIgnoreCase(daOrder.Type)){
                    strUnavailableproducts.add(daItem.Product2.SAP_Ext_ID__c);
                    errorMessage += '<b>' + daItem.Product2.SAP_Ext_ID__c + ', </b>';
                }
                else{
                    OrderItem newItem = new OrderItem(OrderId = createdOrder.id, PriceBookEntryId = pbe.id,UnitPrice=pbe.UnitPrice);
                    for(Clone_Order_Product__mdt orderProductField : orderProductFields) {
                        Generic_Pricing_Helper.setSObjectValue(newItem, daItem, orderProductField.Label, orderProductField.Value_Override_Optional__c, orderProductField.Data_Type__c);
                    }
                                                    
                    System.debug('***inserting newItem ' + newItem);
                    itemsToInsert.add(newItem);
                }
            }
            else {
               errorMessage += '<b>' + daItem.Product2.SAP_Ext_ID__c + ', </b>';
        	}
        }
        if(errorMessage.containsIgnoreCase(',')){
          errorMessage = errorMessage.mid(0, errorMessage.length() -6) +'</p>';
    	}
        try {
            System.debug('ItemsToIsert' +itemsToInsert);
            insert itemsToInsert;
        }
        catch(Exception e) {
            
            // as part of NCPSL-24844 we replace the hardcore error message into custom labels
            errorMessage += System.label.Error_Failed_to_Insert + e.getMessage() + '</p>';
        }
        if(!String.isBlank(errorMessage)) {
		  system.debug('here###');
		  errorMessageLogic(errorMessage,createdOrder);
        }
        
    }
    public static void errorMessageLogic(String errorMessage,Order createdOrder){
	   if(createdOrder.Order_Error_Log__c == null){
                createdOrder.Order_Error_Log__c='';
            }
            String oldLog=createdOrder.Order_Error_Log__c;
               // replaced Exception; Error with Constants as part of NCPSL 24844
            if(oldLog.containsIgnoreCase('Failed to add the following Products to the Order') && !oldLog.containsIgnoreCase(NCPConstants.check_Exception) && !oldLog.containsIgnoreCase(NCPConstants.check_Error)){
                createdOrder.Order_Error_Log__c = '<p>'+oldLog+', '+ errorMessage;                
            }
		// added as part of NCPSL 24844 replaced error message into custom label
        else if(errorMessage.containsIgnoreCase(System.label.Error_Failed_to_Insert)){
                createdOrder.Order_Error_Log__c =oldLog+errorMessage;
            }else if(strUnavailableproducts.size()==0 && errorMessage!=''){
                // as part of NCPSL 24844 we put error message into custom label 
				createdOrder.Order_Error_Log__c =oldLog+'<p>'+System.label.Failed_to_add_Products_pricebook_not_Exist+'</p>' + '<p>'+ errorMessage +'</p>';
            }
        	if(strUnavailableproducts.size()>0 && errorMessage!='')
                
                // as part of NCPSL 24844 we put error message into custom label 
                createdOrder.Order_Error_Log__c = createdOrder.Order_Error_Log__c+'<p>'+System.label.Error_Unavailable_Products +'</p>'+ errorMessage;

          system.debug('here###Msgg'+createdOrder.Order_Error_Log__c);
            update createdOrder;
	}
    // This method will dynamically genereate SOQL for Order and Order Product Clone. If the field is defined 
    // within the custom meta data it will be included within the query. If a value is set Value_Override_Optional__c, this static value will be used in the 
    // cloned record.
    private static String getSOQLQueryFromMetaDataSettings(String orderId) {
        // Get SOQL Fields from Custom Meta Data Settings
        String orderQuery = 'Select RecordTypeId, ';
        for(Clone_Order__mdt daOrderMetaData : orderFields) {
            orderQuery += daOrderMetaData.Label + ', ';
        }

        // Need to include Product2.SAP_EXT_Id__c since it is used in PriceBookEntry Map
        orderQuery += '(select Product2.SAP_Ext_Id__c, Product2.Product_Available__c,';
        for(Clone_Order_Product__mdt daOrderProductMetaData : orderProductFields) {
            orderQuery += daOrderProductMetaData.Label + ', ';
        }

        orderQuery = orderQuery.mid(0, orderQuery.length() -2);
        orderQuery += ' from OrderItems) from Order where ID = \'' + orderId + '\'';
        System.debug(orderQuery);

        return orderQuery;
    }
}