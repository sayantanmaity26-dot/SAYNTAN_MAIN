@IsTest public class KitControllerTest{
    
    @testSetup static void setup() {
        
        Profile p = [SELECT Id,Name FROM Profile WHERE Name = 'Integration'];
        String uniqueUserName = 'integration' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(Alias = 'standt', Email='integrationuser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          UserName=uniqueUserName);
        
        System.runAs(u) {
            // The following code runs as user 'u'
            System.debug('Current User: ' + UserInfo.getUserName());
            System.debug('Current Profile: ' + UserInfo.getProfileId());
            List<Product2> testProd = new List<Product2>();
            for(Integer i=1;i<=2;i++){
                testProd.add(new Product2(Name='PSS KIT - Kit'+i,IsActive=true,Basket__c=true,Material_Type__c='FERT'));
            }
            testProd.add(new Product2(Name='test',IsActive=true,Basket__c=false,Material_Type__c='FERT'));
            insert testProd;
            
            NCP_Basket_Product__c bsktProd = new NCP_Basket_Product__c();
            bsktProd.Quantity__c = 10;
            bsktProd.Basket_Name__c = testProd[0].Id;
            insert bsktProd;
            
        }
        
    }
    static testMethod void fetchDataForKits()
    {
        List<Product2> kitProd = [Select Id from Product2 where Name LIKE '%PSS KIT -%'];
        
        Test.startTest();
        KitController.getKits();
        System.assertEquals(2, kitProd.Size());
        Test.stopTest();
    }
    
    static testMethod void fetchDataForName()
    {
        String searchkey = 'PSS KIT -';
        List<Product2> kitProd = [Select Id from Product2 where Name LIKE '%PSS KIT -%'];
        
        Test.startTest();
        KitController.findByName(searchKey);
        System.assertEquals(2, kitProd.size());
        Test.stopTest();
    }
    
    static testMethod void fetchDataForKitDetails()
    {
        
        List<Product2> kitProd = [Select Id from Product2 Where Name = 'PSS KIT - Kit 1'];
        List<NCP_Basket_Product__c> baskDetail = [Select Id,Basket_Name__c from NCP_Basket_Product__c ];
        
        Test.startTest();
        KitController.findKitDetails(baskDetail[0].Basket_Name__c);
        System.assertEquals(1, baskDetail.Size());
        Test.stopTest();
    }
    
     static testMethod void fetchDataForNationalAcc()
    {
        List<Product2> kitProd = [Select Id from Product2 where Name LIKE '%PSS KIT -%'];
        String prodStr= '[("'+kitProd[0].Id+'","'+kitProd[1].Id+'")]';
        
        Test.startTest();
        KitController.getAllProductRecords();
        KitController.getProd(prodStr);
        System.assertEquals(2, kitProd.Size());
        Test.stopTest();
    }
}