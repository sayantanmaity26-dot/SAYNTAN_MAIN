/*
 *  @name           NCP_Generic_Pricing_Logic
 *  @author         Vinod Puvvada ***vinod.puvvada@accenture.com 
 *  @sprint			MR1 Sprint 1, NCPSL-6894
 *  @created Date	05/19/2020
 *  @description    Handler Method to add and check the Assets to Order Items
*/
public with sharing class NCP_MassLoadController_Helper {
    public static final String end_Tag = ', </b>';
    /* Constructor */
    public NCP_MassLoadController_Helper(){
       
    }
    /* 
	The below Mehtod does Process the SKU's from NCP_MassLoadController Class and returns the success count of Inserted Order Item Records.
	*/
    public static Integer processSKUsForOrderItem(set<String> allSkus , Order orderRec, Map<Id, Asset> assetMap ,set<String> nullAssets) {
        Account accRec;
        set<String> compKeys;
        if(orderRec.Pricebook2.Account_DistributionChannel_ExtID__c != null){
            String concatString =  orderRec.Pricebook2.Account_DistributionChannel_ExtID__c;
            String accSapId =  concatString.substringBefore('+');
            
            accRec = [select id, SAP_Ext_Id__c from Account where SAP_Ext_Id__c=:accSapId  ];//orderRec.accountId
        }
        // call this method to generate Composite Keys
        if(!allSkus.isEmpty())
        {
           compKeys= getCompositeKeys(orderRec.Type , allSkus, accRec);
        }
        //Get all related Pricebook Entries 
        Map<String, PriceBookEntry> pbes = new Map<String, PriceBookEntry>();
        List<PriceBookEntry> lstpbe ;
        system.debug('***CheckRecordtype'+orderRec.Recordtype.DeveloperName);
        if(orderRec.Recordtype.DeveloperName == 'NCP_DRAFT_TAR_ORDER'){
            lstpbe = new List<PriceBookEntry>([select Id,UnitPrice, Account_DisChan_Product2_ExtID__c from PriceBookEntry where Account_DisChan_Product2_ExtID__c in :compKeys ]);
        }
        else{
            lstpbe = new List<PriceBookEntry>([select Id,UnitPrice, Account_DisChan_Product2_ExtID__c from PriceBookEntry where Account_DisChan_Product2_ExtID__c in :compKeys AND Isactive= true ]);
        }
        
       	for(PriceBookEntry pbe : lstpbe){
           	pbes.put(pbe.Account_DisChan_Product2_ExtID__c, pbe);

        }

       return createOrderLineItems(pbes, accRec, orderRec, assetMap, nullAssets );
    }
	
    /*
     * The Method for creating new Order lIne Items based on the input Parameters
     */
    public static Integer createOrderLineItems(Map<String, PriceBookEntry> pbes, Account daAccount, Order createdOrder, Map<Id, Asset> assetMap, set<String> nullAssets) 
    {
        Integer successCount			=	0;
        String errorMessage 			= 	'';
        String formattedOrderType 		= 	'';
        List<OrderItem> itemsToInsert 	= 	new List<OrderItem>();
        
        //Get all Allowed Order Types from Custom Meta Data
		NCP_Order_Quote_Type_Aggregator__mdt configuredTypes = [SELECT Id, DeveloperName, MasterLabel, FG_Type__c, TA_Type__c FROM NCP_Order_Quote_Type_Aggregator__mdt 
                                                              where DeveloperName='Add_Trade_Assets_Button_Controller'];
        
        if(configuredTypes.TA_Type__c.containsIgnoreCase(createdOrder.Type))
        {
            formattedOrderType = 'TA';
        }
        
        // this should not happen but just in case.
        if(assetMap == null || assetMap.size() < 1) 
        {
            errorMessage += '<p>No Trade Assets  are present in the Account.</p>'; 
        } 
        
		/*
		Call the Asset To Order Line Item Convertor Method
		*/
        OrderItemWrapper oItemWrapper = mapAssetsToOLineItems(assetMap, pbes, formattedOrderType, daAccount, createdOrder);
        errorMessage = oItemWrapper.errorMessage;
        itemsToInsert= oItemWrapper.itemsToInsert;
        
        for(String daKey :nullAssets)
        {
            errorMessage += '<b>' + daKey+ end_Tag; 
        }
        if(errorMessage.containsIgnoreCase(','))
        {
          errorMessage = errorMessage.mid(0, errorMessage.length() -6) +'</p>';
    	}
        
        try 
        {
            if(!itemsToInsert.isEmpty())
            {
                Database.SaveResult[] srList = Database.Insert(itemsToInsert, true);
                
                // Iterate through each returned result
                for (Database.SaveResult sr : srList) 
                {
                    if (sr.isSuccess()) 
                    {
                        successCount++;
                    }
                }
            }
        }
        catch(Exception e) 
        {
            errorMessage += '<p>Failed to insert Trade Asset(s)' + e.getMessage() + '</p>';
        }
        
        /*
		Error Log Message Generator 
		*/
        errorLogGenerator(createdOrder, errorMessage);
        
		return successCount;
    }    
    
    /*
	  Converts Assets to OrderLineItems
	*/	
    public static OrderItemWrapper mapAssetsToOLineItems(Map<Id, Asset> assetMap, Map<String, PriceBookEntry> pbes, String formattedOrderType, Account daAccount, Order createdOrder)
    {
        String errorMessage  			= 	'';
        List<OrderItem> itemsToInsert 	= 	new List<OrderItem>();
        
        for(Asset daItem : assetMap.values()) 
        {
            PriceBookEntry pbe = pbes.get(daAccount.SAP_Ext_Id__c + '+' + formattedOrderType + '+' + daItem.Product_SKU_Formula__c);
            
            if(pbe != null) 
            {
                OrderItem newItem = new OrderItem(OrderId = createdOrder.id, PriceBookEntryId = pbe.id, UnitPrice=pbe.UnitPrice,
                                                  Quantity=1, Nestle_Serial_Number__c = daItem.Nestle_Serial_Number__c,
                                                  Serial_Number__c = daItem.Manufacture_Serial_Number__c,
                                                  Trade_Asset_Name__c = daItem.Id,
                                                  Venue__c=daItem.Venue__c);
                itemsToInsert.add(newItem);
            }
            else 
            {
                String daSku = daItem.Product_SKU_Formula__c;
                
                if(String.isEmpty(daSku))
                {
                    errorMessage += '<b>' + daItem.Id + end_Tag; 
                }else
                {
                    errorMessage += '<b>' + daSku+ end_Tag; 
                }
            }
        }
        
         OrderItemWrapper oItemWarapper = new OrderItemWrapper(errorMessage, itemsToInsert);
         return oItemWarapper;
    }
    
    //Generates the Composite Keys based on the order Type , Parent Account, skus
    public static set<String> getCompositeKeys(String orderType, Set<String> orderSkus, Account account){
        String compositeKey = null;
        Set<String> compositeKeys = new Set<String>();
        
        for(String sku : orderSkus)
        {
           compositeKey = account.SAP_Ext_Id__c + '+' + 'TA' + '+' + sku;
		   compositeKeys.add(compositeKey);
        }
        
        return compositeKeys;
    }
    
    // Wrapper Class for Quantity Map and child skus Map 
    public class OrderItemWrapper 
    {
        public String errorMessage  		 = 	'';
        public List<OrderItem> itemsToInsert = 	new List<OrderItem>();
        
        public OrderItemWrapper (String errorMessage, List<OrderItem> itemsToInsert)
        {
            this.errorMessage  = errorMessage;
            this.itemsToInsert = itemsToInsert;
        }
    } 
    
    /*
     Error Log Message Generator 
	*/
    public static void errorLogGenerator(Order createdOrder, String errorMessage)
    {
        Boolean flag_Chk1;
        String 	oldLog;	
        if(createdOrder.Order_Error_Log__c == null)
        {
            createdOrder.Order_Error_Log__c='';
        }
        
        oldLog	=	createdOrder.Order_Error_Log__c;
        
        if(!String.isBlank(errorMessage)) 
        {
            flag_Chk1	=	oldLog.containsIgnoreCase('Failed to add the following Trade Asset(s)') && !oldLog.containsIgnoreCase('Exception') && !oldLog.containsIgnoreCase('Error');
            
            if(flag_Chk1)
            {
                createdOrder.Order_Error_Log__c = '<p>'+oldLog+', '+ errorMessage;
            }else if(errorMessage.containsIgnoreCase('Failed to insert Trade Asset(s)'))
            {
                createdOrder.Order_Error_Log__c =	oldLog+errorMessage;
            }else
            {
                createdOrder.Order_Error_Log__c =	oldLog + '<p>Failed to add the following Trade Asset(s), as they do not exist in the Account\'s Pricebook:</p> <p>'+ errorMessage;
            }
            
            update createdOrder;
        }
    }
    
}