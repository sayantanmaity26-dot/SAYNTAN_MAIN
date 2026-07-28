/*
 * @Author 			Ryan Bailey (Accenture), Vinod Puvvada
 * @Date Created 	11/19/2019
 * @Description		Class will Test add Product to the Standard Price Book if it does not exist.  This is needed for
 * 					Orders inbound from SAP as a standard price book needs to have products defined in order 
 * 					to save Order Line Items for a customers TA or FG Pricebook.
 */
@isTest(seeAllData=false)
public class Product2TriggerHandlerTest {
    
	@isTest
    static void testAddingProductToStandardPriceBook() {
        
        //Instantiate the Pricebook2 record with StandardPricebookId
        //Pricebook2 standardPricebook = new Pricebook2(
        //    Id = Test.getStandardPricebookId(),
        //    IsActive = true
        //);
 
		//Execute an update DML on the Pricebook2 record, to make IsStandard to true
		//update standardPricebook;
        
        //Insert product.  This should be added to Standard Price Book
        //NCP_testUtilityClasses.createProducts();
        
        //Insert product.  This should be added to Standard Price Book
        NCP_testUtilityClasses.createProducts();
        
        //Query the standard pricebook and assert the two materials were added from above.
        List<PriceBookEntry> pbe = [select name from PriceBookEntry where PriceBook2.IsStandard = true and name = 'Test Product'];
        System.debug('PBE ' + pbe);
        System.assert(true, pbe.size() == 2);
        
    }
    
   /* Test Method written for testing whether Basket FG is added to FG Pricebook */
    
     @isTest
    static void testUpdateBasketProductToFGPriceBook() {
        
        List<Product2> retProds=NCP_testUtilityClasses.createBaskets();
        set<Id> bIds =new set<Id>();
        List<Product2> listProd=new List<Product2>();
        for(Product2 p:retProds){
            
            if(!p.Basket__c){
                p.Basket__c=true;
                listProd.add(p);
                
                bIds.add(p.Id);
            }
        }
        update listProd;
        
		Test.startTest();
        NCP_Product_Batch pbatch =new NCP_Product_Batch(bIds);   
        DataBase.executeBatch(pbatch);

        Test.stopTest();
        
         List<PriceBookEntry> pbe = [select name from PriceBookEntry where PriceBook2.IsStandard = true and name = 'Test Product'];
        System.debug('PBE ' + pbe);
        System.assert(true, pbe.size() == 2);
     }
    
    /* Test Method written for testing whether Basket TA is added to FG Pricebook */
    @isTest
    static void testUpdateBasketProductToForTA_Pricebook() {
        
        
        
        //Insert product.  This should be added to Standard Price Book
        List<Product2> retProds=NCP_testUtilityClasses.createBaskets();
        
        retProds[0].Basket__c = false;
        update retProds;
        
        retProds[0].Basket__c = true;
        update retProds;
        
        set<Id> bIds =new set<Id>();
        List<Product2> listProd=new List<Product2>();
        for(Product2 p:retProds){
            
            if(p.Basket__c){
                p.Basket__c=true;
                p.Material_Type__c='ZGNV';
                listProd.add(p);
                
                bIds.add(p.Id);
            }
        }
        update listProd;
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true,Account_DistributionChannel_ExtID__c='29739+TA');
        update standardPricebook;
		Test.startTest();
        NCP_Product_Batch pbatch =new NCP_Product_Batch(bIds);   
        DataBase.executeBatch(pbatch);

        Test.stopTest();
        
        List<PriceBookEntry> pbe = [select name from PriceBookEntry where PriceBook2.IsStandard = true and name = 'Test Product'];
        System.debug('PBE ' + pbe);
        System.assert(true, pbe.size() == 2);
        
    }
}
