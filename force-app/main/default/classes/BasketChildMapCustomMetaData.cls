/*
 * @Author          Vinod Puvvada (Accenture)
 * @Date Created   	6 th March ,2020
 * 
 * Description      class will create a Map of Baskets and child Records Using Custom Meta Data Records
 */
public without sharing class BasketChildMapCustomMetaData {
    
    //This method is called by OrderItemServices Class and QuoteItemServices Class
    public static BasketMapping createBasketChildMap(set<Id> bcodes){
        
        String query 						 = '';
        String compKey 						 = '';
        String stringBuffer 				 = '';
        String basketId 					 = '';
        Map<String, set<String>> daBaskchild = new Map<String, set<String>>();
        Map<String, Decimal> daBaskQuantity  = new Map<String, Decimal>();
        List<NCP_Basket_Product__c> ChildProducts;
        
        if(!bCodes.isEmpty())
        {
           stringBuffer = ' Basket_Name__c IN :bCodes';
        }else{
           stringBuffer = ' Basket_Name__c != NULL';
        }
        
        query = 'SELECT Id, Name, Basket_Name__c, Product_Name__c, Product_SKU__c, Basket_SKU__c, SKU_Basket_Id__c, Quantity__c FROM NCP_Basket_Product__c WHERE Product_SKU__c != NULL AND'+ 
                        stringBuffer+' ORDER BY Basket_Name__c';
        ChildProducts= Database.query(query);

        if(!ChildProducts.isEmpty())
        {
            for(NCP_Basket_Product__c n:ChildProducts)
            {
                compKey = n.Product_SKU__c + '+' + n.Basket_SKU__c;
                /** Map of composite key w.r.t quantity **/
                daBaskQuantity.put( compKey , n.Quantity__c);
                basketId=n.Basket_SKU__c;
                if(!daBaskchild.containsKey(basketId))  
                    {
                       daBaskchild.put(basketId, new set<String>{ n.Product_SKU__c});
                    }
                else
                	{
                       daBaskchild.get(basketId).add(n.Product_SKU__c);
                	}
                }
       		 } 
        
        BasketMapping bdataMAP = new BasketMapping(daBaskchild, daBaskQuantity);
        return bdataMAP;
    }
    
    
    //This method will return the basket Records    
    public static Map<Id, Product2> getBasketRecords( set<Id> allProdIds )
    {
        //fetch all the Baskets 
        Map<Id, Product2> baskets= new Map<Id, Product2>([SELECT Id, Material_Type__c,ProductCode,SAP_Ext_Id__c ,Name FROM
                                                          Product2 WHERE Id IN :allProdIds AND SAP_Ext_Id__c!=NULL AND Basket__c = TRUE ]); 
        
        return baskets;
    }
     
    // Wrapper Class for Quantity Map and child skus Map
    public class BasketMapping {

        public Map<String, set<String>> baskBySkus;
		public Map<String, Decimal> baskByQuantities;
        
		public BasketMapping(Map<String, set<String>> baskBySkus, Map<String, Decimal> baskByQuantities) {
            this.baskBySkus = baskBySkus;
            this.baskByQuantities = baskByQuantities;
		}
    }
    
}
