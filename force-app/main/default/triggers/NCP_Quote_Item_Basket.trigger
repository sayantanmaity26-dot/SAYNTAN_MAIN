trigger NCP_Quote_Item_Basket on QuoteLineItem (after insert) {
	if(!GlobalUtilities.triggerBypassUser('NCP_Quote_Item_Basket'))
        {  
            QuoteItemHandler.triggerHandler();
        }
}