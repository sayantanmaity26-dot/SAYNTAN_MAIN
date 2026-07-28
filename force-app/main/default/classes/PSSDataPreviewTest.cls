@isTest
public class PSSDataPreviewTest {
    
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
    
    static testMethod void fetchwrapperDataPSSTest()
    {
        List<Product2> prodList=[SELECT ID FROM PRODUCT2];
        system.debug('seializeDetails1 :'+prodList[0]);
        FetchVariable fetchObj=new FetchVariable();
        fetchObj.Year='2022';
        fetchObj.shippingCharge='No';
        fetchObj.ShipmentType='Seasonal Promotion';
        fetchObj.shipDate='February 10, 2022';
        fetchObj.PromoSeason='Winter';
        fetchObj.ProgramType='Brew Only';
        fetchObj.PoIdentifier='Test';
        fetchObj.PackSize='5 Oz.';
        fetchObj.ExcludedSegments='0605;0201';
        fetchObj.ExcludedFSM='FSM9999;FSM0045';
        fetchObj.ExcludedBanner='B0001;B0002';
        fetchObj.KitDetails=prodList[0].ID;
        
        string seializeDetails=JSON.serialize(fetchObj);
        system.debug('seializeDetails :'+seializeDetails);
        seializeDetails='[['+seializeDetails+']]';
        Test.startTest();
        PSSDataPreview.fetchwrapperDataPSS(seializeDetails);
        system.assertEquals(fetchObj.PromoSeason, 'Winter');
        Test.stopTest();
        
    }
    
}