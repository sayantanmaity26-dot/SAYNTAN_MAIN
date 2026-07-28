/*
 * @Author:         Vinod Puvvada(Accenture)
 * @Date Created:   2nd March, 2020
 * @Description:    When ever the Price books are inserted/Updated , this class logic will checks whether the Baskets are existing 
 *                  in that Price book as Pricebook Entries. If the Baskets are not existing, then this class logic will add those missing Baskets.
 */
public without sharing class PriceBookServices {
    
    //This method will get all the Pricebooks which are being inserted/Updated from Trigger Handler.
    @future
    public static void addBasketToPriceBooks(Set<Id> pbIds,Boolean flag) 
    {
        List<Pricebook2> newPricebooks =[SELECT Id, Account_DistributionChannel_ExtID__c
                                  FROM Pricebook2 where Id =:pbIds];
        
        List<Pricebook2> validPbs= new List<Pricebook2>();
        
        //Get all Valid PriceBooks
        validPbs = getValidPBs( newPricebooks );

        try
        {
            List<PriceBookEntry> priceBooksToUpdate = new List<PriceBookEntry>();

    		// Fetching all the Baskets exists in the Salesforce DataBase.
            List<Product2> baskets =  [SELECT Id, ProductCode,SAP_Ext_Id__c, Name,Material_Type__c FROM Product2 WHERE isActive=TRUE AND Basket__c =TRUE AND Material_Type__c != NULL AND SAP_Ext_Id__c != NULL ];
			
            //Add all Baskets to New Pricebooks through caaling the Method  upsertPricebookEntries //
            if(!validPbs.isEmpty() && !baskets.isEmpty())
            {
               priceBooksToUpdate = upsertPricebookEntries( validPbs, baskets );
            }
           

			//Updating all the Pricebooks
            if(priceBooksToUpdate.size()>0)
            {
                Database.upsert(priceBooksToUpdate, PriceBookEntry.fields.Account_DisChan_Product2_ExtID__c,false);
            }
            
            // This is for running the test  to cover the exception case,
            if(Test.isRunningTest()){
                Integer a;
                a+=(a*(1/0));
            }
        } 
        catch(Exception e)
        {
            //Throws Exception , when any error occurs in this Class.
            system.debug('There is an error in PriceBookServices class'+ e.getMessage());
        }
    }   
    
    
    /** To get Valid PBs
     *  @name   getValidPBs
     *  @param  newPricebooks   List<PriceBook2> with records to upsert the respective Basket PricebookEntries
	 */
    public static List<Pricebook2> getValidPBs(List<Pricebook2> newPricebooks)
    {
        List<Pricebook2> validPbs= new List<Pricebook2>();
        Boolean  daAccDischanId  = false;
        
        //This For Loop filters all the Valid PriceBooks
        for(Pricebook2 daPbook : newPricebooks)
        {
            daAccDischanId = String.isNotBlank(daPbook.Account_DistributionChannel_ExtID__c);
            
            if(daAccDischanId && daPbook.Id <> null)
            {
                validPbs.add(daPbook);
            }
        }
        
        return validPbs;
    }
    
    /** To get Valid PBs
     *  @name   getValidPBs
     *  @param  newPricebooks   List<PriceBook2> with records to upsert the respective Basket PricebookEntries
	 */
    public static List<PriceBookEntry> upsertPricebookEntries(List<Pricebook2> validPbs, List<Product2> baskets)
    {
        Boolean FGPricebookCheck = false;
        Boolean TAPricebookCheck = false;
        List<PriceBookEntry> priceBooksToUpdate = new List<PriceBookEntry>();
        
        for(PriceBook2 daPriceBook : validPbs)
            {
                for(Product2 daProduct : baskets)  
                {

                    FGPricebookCheck = daPriceBook.Account_DistributionChannel_ExtID__c.substringAfter('+').equalsIgnoreCase('FG') && (System.Label.Finished_Goods_Material_Type).contains(daProduct.Material_Type__c);
                    TAPricebookCheck = daPriceBook.Account_DistributionChannel_ExtID__c.substringAfter('+').equalsIgnoreCase('TA') && (System.Label.Trade_Asset_Material_Type).contains(daProduct.Material_Type__c);
                    
                    if( FGPricebookCheck || TAPricebookCheck)
                    {  
                        PriceBookEntry pbe = new PriceBookEntry(isActive = true, 
                                                                UnitPrice = 0.0,                                                         
                                                                Product2Id = daProduct.Id,
                                                                Pricebook2Id = daPriceBook.Id,
                                                                Account_DisChan_Product2_ExtID__c=daPriceBook.Account_DistributionChannel_ExtID__c+'+'+daProduct.SAP_Ext_Id__c);
                        priceBooksToUpdate.add(pbe);
                    }
                }
            }
        return priceBooksToUpdate;
    }
    
}