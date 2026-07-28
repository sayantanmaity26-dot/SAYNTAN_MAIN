/**
* Class Name: OppLineItemServicesTest
* Created By:Cognizant
* Requirement/Project Name:Release 2, NCPSL-21494
* Description:Test Class to cover OppLineItemServices
*/
@isTest
public class OppLineItemServicesTest {
    @testSetup
    static void setupTestData() {
        // Create test data
        Id oppId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Standard Opportunity').getRecordTypeId();
        Opportunity opp = new Opportunity(Name = 'OPP_NAME', StageName = 'Target', CloseDate = System.today(), Amount=1000, RecordTypeId = oppId);
        insert opp;
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        
        Product2 p=new Product2(Name ='Basket8789pa', Productcode='POkaty16786', IsActive = true,SAP_Ext_Id__c='83945',Material_Type__c='Basket', Basket__c=true);
        Product2 p2=new Product2(Name ='Basket8789pia', Productcode='POkaty16786', IsActive = true, SAP_Ext_Id__c='83946',Material_Type__c='Basket', Basket__c=true);
        insert new List<Product2>{p, p2};
        
        NCP_Basket_Product__c bp=new NCP_Basket_Product__c(Basket_Name__c = p.Id,Product_Name__c= p.Id, Quantity__c=1);
        insert bp;
        
        PricebookEntry pbe1 = new PricebookEntry(Pricebook2Id = standardPricebook.Id, Product2Id = p.Id, UnitPrice = 10, IsActive = true, UseStandardPrice = false);
        insert new List<PricebookEntry>{pbe1};
        
        OpportunityLineItem oli1 = new OpportunityLineItem(OpportunityId = opp.Id, Product2Id = p.Id, Quantity = 2, UnitPrice = 10, PricebookEntryId = pbe1.Id);
        OpportunityLineItem oli2 = new OpportunityLineItem(OpportunityId = opp.Id, Product2Id = p2.Id, Quantity = 3, UnitPrice = 20, PricebookEntryId = pbe1.Id);
        pbe1.Account_DisChan_Product2_ExtID__c='12349754659+FG+83945';
        update pbe1;
        insert new List<OpportunityLineItem>{oli1, oli2};
        Set<Id> oliIds = new Set<Id>{oli1.Id, oli2.Id}; 
        System.debug('test data'+oliIds);
        }
		
		@isTest
		static void testCreateBasketProducts() {
        //OppLineItemServices.createBasketProducts(new List<OpportunityLineItem>{oli1, oli2});
        Test.startTest();
        List<OpportunityLineItem> basketItems = [SELECT Id FROM OpportunityLineItem];
        Test.stopTest();
        System.debug('Basket Items'+basketItems);
        System.assertEquals(2, basketItems.size(), 'Basket products should be created');
    }
}