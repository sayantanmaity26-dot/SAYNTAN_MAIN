public class QuoteItemHandler {
    public static void triggerHandler() 
    {
        if (Trigger.isAfter ) 
        {
            if (Trigger.isInsert || Trigger.isUpdate ) 
            {
                if(!Boolean_Order_Item.flag){
                    QuoteItemServices.addChildsToBasketOrder(Trigger.new);
                }
            }
            
        }
    }   
}