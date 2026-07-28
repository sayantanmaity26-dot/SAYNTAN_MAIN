/**
* Class Name: OppLineItemServices
* Created By:Cognizant
* Requirement/Project Name:Release 2, NCPSL-21494
* Description:Created a handler class which will invoke this class and base on the business logic opportunity line item will be created for basket products.
*/
public class OppLineItemServices {
    public static boolean isTriggered = false;
    public static void createBasketProducts(List<OpportunityLineItem> oppList){
        Set<Id> allProdIds = new Set<Id>();
        Map<Id,List<NCP_Basket_Product__c>> basketvsProduct = new  Map<Id,List<NCP_Basket_Product__c>>();
        Set<Id> basketProdId = new Set<Id>();
        Set<Id> oppIds = new Set<Id>();
        for(OpportunityLineItem oppline : oppList){
            allProdIds.add(oppline.Product2Id);
            oppIds.add(oppline.OpportunityId);
            
        }     
        // created set of basketproduct line item Id
      /*  for(opportunitylineitem basketprodlist:[Select id from opportunitylineitem where product2.Basket__c=true and id in: oppList] ){
            basketProdId.add(basketprodlist.Id);
        }*/
        
        // Fetch related basket products 
        Map<Id, NCP_Basket_Product__c>basketProds =new Map<Id, NCP_Basket_Product__c>( [Select id,Basket_Name__c,Product_Name__c,Quantity__c from NCP_Basket_Product__c where Basket_Name__c In: allProdIds AND Basket_Name__r.Basket__c = TRUE ]);
        List<NCP_Basket_Product__c> productList;
        for(NCP_Basket_Product__c ncpb : basketProds.values()){
            productList = new List<NCP_Basket_Product__c>();
            allProdIds.add(ncpb.Product_Name__c);
            if(basketvsProduct.containskey(ncpb.Basket_Name__c)){
                productList = basketvsProduct.get(ncpb.Basket_Name__c);
                productList.add(ncpb);
                basketvsProduct.put(ncpb.Basket_Name__c, productList);                
            } else {
                basketvsProduct.put(ncpb.Basket_Name__c,new List<NCP_Basket_Product__c>{ncpb});
            }
        }
        
        //Map Priceookentry and product
        List<PricebookEntry> pbeList = [
            SELECT Id, Product2Id, Pricebook2Id, UnitPrice 
            FROM PricebookEntry 
            WHERE Product2Id IN :allProdIds
            AND Pricebook2Id IN (SELECT Pricebook2Id FROM Opportunity WHERE Id IN :oppIds)
        ];
        
        Map<Id,PricebookEntry> mapProductPriceBookEntry = new Map<Id, PricebookEntry>();
        for(PricebookEntry pbe : pbeList){
            mapProductPriceBookEntry.put(pbe.product2Id,pbe);
        }
        // Insert oppLineItem
        List<Id> lstBundledProdIds = new List<Id>{};
            List<OpportunityLineItem> newLineItemLst = new List<OpportunityLineItem>();
        try { 
        for(OpportunityLineItem oppLineItem : [Select id,OpportunityId,Product2Id,Quantity,UnitPrice,PricebookEntryId from opportunitylineitem where product2.Basket__c=true and id in: oppList]){
                for(NCP_Basket_Product__c ncp : basketvsProduct.get(oppLineItem.product2Id)){
                    OpportunityLineItem oli = new OpportunityLineItem();
                    oli.OpportunityId = oppLineItem.OpportunityId;
                    oli.Product2Id = ncp.Product_Name__c;
                    oli.Quantity = oppLineItem.Quantity * ncp.Quantity__c;
                   // Commented the below line as a part of bug NCPSL-21664
                   // oli.UnitPrice = oppLineItem.UnitPrice;
                   // Added the below line as a part of bug NCPSL-21664
                    oli.UnitPrice = mapProductPriceBookEntry.get(ncp.Product_Name__c).UnitPrice;
                    oli.PricebookEntryId = mapProductPriceBookEntry.get(ncp.Product_Name__c).Id;                    
                    newLineItemLst.add(oli);                    
                }
            }          
        
       
           // delete [select id from opportunityLineItem where id in:basketProdId];
           delete [Select id from opportunitylineitem where product2.Basket__c=true and id in: oppList];
            if(!newLineItemLst.isEmpty()) {
                isTriggered = true;
                insert newLineItemLst;                
            }
            
        } catch (DmlException e) {
            //Added as a part of NCPSL-22849
         
            for (OpportunityLineItem oppLineItem : oppList) {
                   
                        oppLineItem.addError(e.getMessage());
                }
            ///End NCPSL-22849
            HandleCustomException.logException(e, 'Opportunity Product Service',null,null);
        } 
    }
}