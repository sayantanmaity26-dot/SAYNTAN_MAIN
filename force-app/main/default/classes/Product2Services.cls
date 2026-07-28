/*
 * @Author 			Ryan Bailey (Accenture)
 * @Date Created 	11/19/2019
 * @Description		Class will add Product to the Standard Price Book if it does not exist.  This is needed for
 * 					Orders inbound from SAP as a standard price book needs to have products defined in order 
 * 					to save Order Line Items for a customers TA or FG Pricebook.
 */
public without sharing class Product2Services 
{
    //## Get the schedule hour for to run the batch Job for Baskets Load
		static final String scheduleHour = System.label.Schedule_hour_for_Basket_Batch_Job;
    	static Boolean ExtIdNullCheck	  = FALSE;
        static Boolean materialNullCheck = FALSE;
    
    public static void addProductToStandardPriceBook(List<Product2> newProducts) {
       try
       {
        Set<Id> productsByStandardPriceBook = new Set<Id>();
        List<PriceBookEntry> priceBooksToInsert = new List<PriceBookEntry>();
        
        // get the standard pricebook
        PriceBook2 standardPriceBook = [select id from PriceBook2 where isStandard = true limit 1];
        
        // Get all the Product IDs that are associated to the Standard Price Book
        // Updated query to make it selective since there are more than 200,000 PriceBookEntries Defined.
        for (PriceBook2 daPriceBook : [select id, (select Product2Id from PriceBookEntries where Account_DisChan_Product2_ExtID__c = null and PriceBook2.IsStandard = true) from PriceBook2 where isStandard = true limit 1]) {
            for(PriceBookEntry daPriceBookEntry : daPriceBook.PriceBookEntries) {   
                productsByStandardPriceBook.add(daPriceBookEntry.Product2Id);
            }
        } 
        
        // Iterate over new products to be inserted, add them to the Standard Price Book if they don't exist.
        for(Product2 daProduct : newProducts) {
            if(!(productsByStandardPriceBook.contains(daProduct.Id)))
            {
            	PriceBookEntry pbe = new PriceBookEntry(isActive = true, 
                                                        UnitPrice = 1.0,                                                         
                                                        Product2Id = daProduct.Id,
                                                        Pricebook2Id = standardPriceBook.Id);
                priceBooksToInsert.add(pbe);
            }
        }
        insert priceBooksToInsert;
		
    	}
        catch(Exception e)
    	{
        	system.debug('There is an error in Product2 service class'+ e);
    	}
    }
    
    
  /*
 * @Author 			Vinod Puvvada (Accenture)
 * @Date Created 	11 th March , 2020
 * @Requirement     NCPSL-5839 , MVP+ Sprint 2
 * @Description		This Method will add the Basket Product to all the Existing Pricebooks on the basis on the Material Type , this works in insert mode and update mode.
 */  
    public static void addProductToPriceBoks(List<Product2> newProducts)
    {
        set<Id> BasketIds=new set<Id>();
                
        try
        {
            //Filter all the authorized baskets based on the skusBasketByItems Map
            for(Product2 p:newProducts)
            {
                ExtIdNullCheck		= 	String.isNotBlank(p.SAP_Ext_Id__c);
                materialNullCheck 	=	(System.Label.Finished_Goods_Material_Type).contains(p.Material_Type__c)  || (System.Label.Trade_Asset_Material_Type).contains(p.Material_Type__c);
                if( p.Basket__c && materialNullCheck && ExtIdNullCheck)
                {
                    BasketIds.add(p.Id);
                }
            }

            //Calling the Batch Class to Upsert the Pricebook Entries , for the valid Basket Products
            if(!BasketIds.isEmpty())
            {
                // calls the schedular method and schedules the Job
                scheduleBasketBatchJob(BasketIds);
            }
            
        }
        catch(Exception e)
        {
            //Throws Exception , when any error occurs in this Class.
            system.debug('There is an error in Product2Services.addProductToPriceBook class Insert Trigger Context'+ e);
        }

    }
	
    
 /*
 * @Author 			Vinod Puvvada (Accenture)
 * @Date Created 	11 th March , 2020
 * @Requirement     NCPSL-5839 , MVP+ Sprint 2
 * @Description		This Method will add the Basket Product to all the Existing Pricebooks on the basis on the Material Type , this works in 
 *  update mode.
 */
    public static void addProductToPriceBook(List<Product2> newProducts, List<Product2> oldProducts) 
    {
        set<Id> updatedBasketIds=new set<Id>();
        Boolean isUpdatedBasket = false;
        try{
            //Filter all the authorized baskets based on the skusBasketByItems Map
                for(Product2 p : newProducts )
                {
                    Product2 oldVal=(Product2)Trigger.oldMap.get(p.Id);
                    
                    isUpdatedBasket = ( ( (!oldVal.Basket__c) && (p.Basket__c) ) ||
                            ( (p.Basket__c) && ( ( (p.SAP_Ext_Id__c != null) && (oldVal.SAP_Ext_Id__c != p.SAP_Ext_Id__c) ) || ( (p.Material_Type__c != null) && (oldVal.Material_Type__c != p.Material_Type__c) ) ) ) );
                    
                    ExtIdNullCheck		= 	String.isNotBlank(p.SAP_Ext_Id__c);
                    materialNullCheck 	=	(System.Label.Finished_Goods_Material_Type).contains(p.Material_Type__c)  || (System.Label.Trade_Asset_Material_Type).contains(p.Material_Type__c);
                    if(isUpdatedBasket && ExtIdNullCheck && materialNullCheck)
                    {
                        updatedBasketIds.add(p.Id);                
                    
                    }
                }
               //Calling the Batch Class to Upsert the Pricebook Entries , for the valid Basket Products 
                if(!updatedBasketIds.isEmpty())
                {
                    // calls the schedular method and schedules the Job
                    scheduleBasketBatchJob(updatedBasketIds);
                }
        	} 
        catch(Exception e)
        {
            //Throws Exception , when any error occurs in this Class.
            System.debug('There is an error in Product2Services.addProductToPriceBook class Update Trigger Context'+ e);
        }

     }
    
/*
 * @Author 			Vinod Puvvada (Accenture)
 * @Date Created 	15th JULY, 2020
 * @Requirement     NCPSL-9799 , Sprint 2.2
 * @Description		This Method will schedules the Batch Job to run at specified Time 
*/ 

    public static void scheduleBasketBatchJob(set<Id> BasketIds )
    {
        DateTime scheduledTime;
        Integer intFmtScheduleHour = Integer.valueOf(scheduleHour);
        Integer bsize =getBatchSize();
        //Instantiate the Batch class
        NCP_Product_Batch pbatch =new NCP_Product_Batch(BasketIds);
        
        //check whether the configured Time is greater than the current Time
		scheduledTime = DateTime.newInstance(DateTime.now().year() ,DateTime.now().month() , DateTime.now().day(), intFmtScheduleHour, 1,0);

        Long timeGapWithCurrentTime = scheduledTime.getTime()-DateTime.now().getTime();
        timeGapWithCurrentTime=timeGapWithCurrentTime/(60000);
        Integer triggerTimeInMinutes = (Integer) timeGapWithCurrentTime;
        String timedate= String.valueOf(DateTime.now());
        
        // ## Schedule the batch to run at scheduled Time ##
        System.scheduleBatch(pbatch,'Basket Pricebook Replication '+timedate, triggerTimeInMinutes, bsize);
    }
    
    
 /** Get Batch Size **/
    public static Integer getBatchSize(){
        /**fetching the batch size from Custom Label ***/
            String batchSize = System.Label.Batch_Size_for_Product2Services_Basket;
            Integer bSize = Integer.valueOf(batchSize.deleteWhitespace());
          	return bSize;
    }
}
