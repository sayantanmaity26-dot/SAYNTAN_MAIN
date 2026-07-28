public with sharing class DeleteProductsApex {
    
   //delete multiple QuoteLineItem record in LWC
    @AuraEnabled(cacheable=true)
    public static List<QuoteLineItem> fetchQLIRecord(String quoteId){
        System.debug('quote id='+quoteId);
        List<QuoteLineItem> qliList = [
            SELECT Id,
                   QuoteId,
                   Product2Id,
                   Product2.Name,
                   SKU__c,
                   Equipment_Type_UI__c,
                   Type__c,
                   Sell_Unit_of_Measure__c,
                   Quantity,
                   UnitPrice,
                   Comped__c,
                   toLabel(Ownership_Status__c)
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
        ];
        // Added Equipment_Type_UI__c for NCPSL-16215
        return qliList;
    }

    @AuraEnabled
    public static List<QuoteLineItem> deleteMultipleQLIRecord(List<String> qliObj){

        //  ADDED for NCPSL-24525 — Draft status validation start
        List<QuoteLineItem> qliObjList = [ 
            SELECT Id, QuoteId, Quote.Status 
            FROM QuoteLineItem 
            WHERE Id IN :qliObj 
        ]; 

        for (QuoteLineItem qli : qliObjList) { 
            if (qli.Quote.Status != 'Draft') { 
                throw new AuraHandledException(
                    'Products can only be deleted when the quote is in Draft status.' 
                ); 
            }
        } // NCPSL-24525 end 

        List<QuoteLineItem> qliObjItem = new List<QuoteLineItem>();
        Id quoteId;

        for(QuoteLineItem qli : qliObjList){
            qliObjItem.add(qli);
            quoteId = qli.QuoteId;
        }

        if(qliObjItem.size() > 0){
            try{
                delete qliObjItem;
            }
            catch (Exception exp) {
                throw new AuraHandledException(exp.getMessage());
            }
        }

        return fetchQLIRecord(quoteId);
    }
}