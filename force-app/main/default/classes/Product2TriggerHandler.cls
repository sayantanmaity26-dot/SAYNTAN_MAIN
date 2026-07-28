/*
* @Author 			Ryan Bailey (Accenture) , Vinod Puvvada (Accenture)
* @Date Created 	11/19/2019
* @Requirement     NCPSL-5839 
* @Description		Class will add Product to the Standard Price Book if it does not exist.  This is needed for
* 					Orders inbound from SAP as a standard price book needs to have products defined in order 
* 					to save Order Line Items for a customers TA or FG Pricebook.
* 					Use case 2: Added a additional Method for adding the Basket Products to FG/TA Pricebooks, based on Basket Checkbox
*/
public class Product2TriggerHandler {
    
    public static void triggerHandler() 
    {
        if (Trigger.isAfter) 
        {
            if (Trigger.isUpdate) 
            {	
                //Adds Basket products to FG/TA Pricebooks, based on Basket Checkbox and Basket Material Type
                if(!GlobalUtilities.triggerBypassUser('Product2Services.addProductToPriceBook')){
                    Product2Services.addProductToPriceBook(Trigger.new,Trigger.old);
                }
            }
            if (Trigger.isInsert) 
            {
                //Adds New products to Standard Pricebook
                Product2Services.addProductToStandardPriceBook(Trigger.new);
                
                //Adds Basket products to FG/TA Pricebooks, based on Basket Checkbox and Basket Material Type
                if(!GlobalUtilities.triggerBypassUser('Product2Services.addProductToPriceBoks')){
                    Product2Services.addProductToPriceBoks(Trigger.new);    
                }
            }
        
        
    }    
    }
}