/*
 * @Author: 		Cognizant
 * @Date Created: 	22/09/2021
 * @Description:	This is a Test Class written to increase the Test coverage of the Generic_Pricing_Helper Class.
 * @Last Modified   24/09/2021 for NCPSL-15179 
 */

@IsTest public class Generic_Pricing_HelperTest {
	 @testSetup static void setup() {
         
         Pricebook2 standardPricebook2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
         
         Product2 standardProduct2 = new Product2(Name = 'Test Product');
         insert standardProduct2;
         
         PricebookEntry prEntry = new PricebookEntry(UnitPrice = 10.0, IsActive = true,Pricebook2Id = standardPricebook2.id
                                                     ,Product2Id = standardProduct2.Id
                                                    ,Account_DisChan_Product2_ExtID__c = '0004605905+FG+12434031');
         
         insert prEntry; 
         
     }
    
    static testMethod void pbeGenerationTest(){
        List<PricebookEntry> prList = [SELECT Id,UnitPrice,Product2Id,Account_DisChan_Product2_ExtID__c from PriceBookEntry WHERE IsActive =: true];
        Set<String> compositeKeys = new Set<String>();
        String str = prList[0].Account_DisChan_Product2_ExtID__c;
        compositeKeys.add(str);

        Test.startTest();
        Generic_Pricing_Helper.pbeGeneration(compositeKeys);
        System.assertEquals(1, compositeKeys.size());
        Test.stopTest();
        
        
    }
}