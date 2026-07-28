public class KitController {
    @AuraEnabled
    public static List <Product2> getKits() {
        return [SELECT Id, Name, StockKeepingUnit,Product_Brand__c,Type__c,Sales_UoM__c 
                FROM Product2 Where Name LIKE '%PSS KIT%' AND IsActive = true AND Material_Type__c='FERT' AND Basket__c = true ORDER BY createdDate ASC ];
    }    
    @AuraEnabled(cacheable = false)
    public static List<Product2> findByName(String searchKey) {
        system.debug('searchKey :'+searchKey);
        String name =  '%'+ searchKey + '%';
        List<Product2> filterdeList= [SELECT Id, Name,Product_Brand__c, StockKeepingUnit,Type__c,Sales_UoM__c 
                FROM Product2 WHERE name LIKE :name AND Name LIKE '%PSS KIT%' AND IsActive = true AND Material_Type__c='FERT' AND Basket__c = true ORDER BY createdDate ASC limit 30];
        system.debug('filterdeList :'+filterdeList);
        return filterdeList;
    }
    
     @AuraEnabled
    public static List<NCP_Basket_Product__c> findKitDetails(Id selectedKitId) {
        System.debug('selectedKitId: ' +selectedKitId);
        System.debug('query: ' +[SELECT id, Product_Name__r.Name, Quantity__c FROM NCP_Basket_Product__c WHERE Basket_Name__c=:selectedKitId]);
        return [SELECT id, Product_Name__r.Name, Quantity__c FROM NCP_Basket_Product__c WHERE Basket_Name__c=:selectedKitId];
    }
    
    /**************************** Product search for National Promotiom *****************************************/
     @AuraEnabled
    public static List <Product2> getProd(String prodId) {
        
        /*return [SELECT Id, Name, StockKeepingUnit, Product_Brand__c,Type__c,Sales_UoM__c 
                FROM Product2 LIMIT :rowLimit OFFSET :rowOffset];*/
        System.debug('prodId :'+prodId);
        
        prodId = prodId.replace('[','').replace(']', '');
        prodId = prodId.replace('"', '');
        List<String> prodRecordId = prodId.split(',');
        System.debug('prodRecordId :'+prodRecordId);
        
        List<Product2> prodRecord =[SELECT Id, Name ,StockKeepingUnit,Basket__c
                					FROM Product2 WHERE Id =:prodRecordId AND IsActive = True AND Material_Type__c = 'FERT'
                					ORDER BY Name ASC];
        System.debug('prodRecord : '+prodRecord);
        return prodRecord;
        
    }
    
    @AuraEnabled
    public static ProductWrapper getAllProductRecords(){
        ProductWrapper prodWrapper= new ProductWrapper();
       
            prodWrapper.productsList = [SELECT Id, Name, StockKeepingUnit, Product_Brand__c,Type__c,Sales_UoM__c 
                						FROM Product2 WHERE IsActive = True AND Material_Type__c = 'FERT' ORDER BY Name ASC];
            prodWrapper.totalRecords = [SELECT COUNT() FROM Product2 WHERE IsActive = True AND Material_Type__c = 'FERT'];
        
        return prodWrapper;
    }
    
    public class ProductWrapper{
        @AuraEnabled
        public Integer totalRecords = 0;
        @AuraEnabled
        public List<Product2> productsList = new List<Product2>();
    }
    
    /*******************************************************************************************************/

}