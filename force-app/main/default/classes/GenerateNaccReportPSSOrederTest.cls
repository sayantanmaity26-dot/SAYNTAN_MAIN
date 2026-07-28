@isTest 
public class GenerateNaccReportPSSOrederTest{
    
    @testSetup 
    public static void setup(){
        
        Profile p = [SELECT Id,Name FROM Profile WHERE Name = 'Integration'];
        String uniqueUserName = 'integration' + DateTime.now().getTime() + '@testorg.com';
        User u = new User(Alias = 'standt', Email='integrationuser@testorg.com',
                          EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                          LocaleSidKey='en_US', ProfileId = p.Id,
                          TimeZoneSidKey='America/Los_Angeles',
                          UserName=uniqueUserName);
        
        System.runAs(u){
            // The following code runs as user 'u'
            System.debug('Current User: ' + UserInfo.getUserName());
            System.debug('Current Profile: ' + UserInfo.getProfileId());
            
            List<Pricebook2> testPb = new List<Pricebook2>();
            List<Account> testAcc = new List<Account>();
            List<Product2> testProd = new List<Product2>();
            List<NCP_Basket_Product__c> bsktProd = new List<NCP_Basket_Product__c>();
            List<PricebookEntry> standardPrice = new List<PricebookEntry>();
        	List<PricebookEntry> testPbe = new List<PricebookEntry>();
                    	
            //Create Kits
            for(Integer i=1;i<=2;i++){
                testProd.add(new Product2(Name='PSS KIT -'+i, SAP_Ext_Id__c='PS0200001'+i, IsActive=true,Basket__c=true,Material_Type__c='FERT'));
            }
            testProd.add(new Product2(Name='SBUX Cookie Crumble', SAP_Ext_Id__c='1247800', IsActive=true, Basket__c=false, Material_Type__c='FERT'));
            testProd.add(new Product2(Name='SBUX Hazelnut Topping', SAP_Ext_Id__c='1247801',IsActive=true, Basket__c=false, Material_Type__c='FERT'));
            testProd.add(new Product2(Name='test', IsActive=true, SAP_Ext_Id__c='1247802', Basket__c=false, Material_Type__c='FERT'));
            system.debug('testProd:  '+ testProd);
            insert testProd;
            system.debug('products:  '+testProd[0]+'#'+testProd[1]+'#'+testProd[2]+'#'+testProd[3]+'#'+testProd[4]);
            
            //Create Basket Products
            //for(Integer i=1;i<=2;i++){
                bsktProd.add(new NCP_Basket_Product__c(SKU_Basket_Id__c= '1247800+PS02000011', Quantity__c = 5, Basket_Name__c = testProd[0].Id, Product_Name__c= testProd[2].Id));
            	bsktProd.add(new NCP_Basket_Product__c(SKU_Basket_Id__c= '1247801+PS02000012',Quantity__c = 10, Basket_Name__c = testProd[1].Id, Product_Name__c= testProd[3].Id));
            //}
            system.debug('bsktProd:  '+ bsktProd);
            insert bsktProd;
            system.debug('basketprod:  '+bsktProd[0]+'#'+bsktProd[1]);
                                    
        	// Get standard price book ID.
        	Id pricebookId = Test.getStandardPricebookId();
        
        	// Insert a price book entry for the standard price book.
        	standardPrice.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = testProd[2].Id,UnitPrice = 10000, IsActive = true,
                                                             UseStandardPrice=false));
            standardPrice.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = testProd[3].Id,UnitPrice = 10000, IsActive = true,
                                                             UseStandardPrice=false));
            standardPrice.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = testProd[4].Id,UnitPrice = 10000, IsActive = true,
                                                             UseStandardPrice=false));
            system.debug('standardPrice:  '+ standardPrice);
        	insert standardPrice;
            system.debug('stdPrice:  '+standardPrice[0]+'#'+standardPrice[1]+'#'+standardPrice[2]);
            
            //Create Custom Pricebooks           
            for(Integer i=1;i<=2;i++){
           		testPb.add(new Pricebook2(Name='000596084'+i+'FG', isActive=true));
            }
            testPb.add(new Pricebook2(Name='0005960877'+'FG', isActive=true));
            system.debug('testPb:  '+ testPb);
        	insert testPb;
            system.debug('custom PB:  '+testPb[0]+'#'+testPb[1]+'#'+testPb[2]);
                       
            //Create Custom Pricebookentry
            for(Integer i=1;i<=2;i++){
                Integer customPrice=1200+10*i;
                testPbe.add(new PricebookEntry(Pricebook2Id = testPb[i-1].Id, Product2Id = testProd[2].Id, UnitPrice = customPrice, IsActive = true));
                testPbe.add(new PricebookEntry(Pricebook2Id = testPb[i-1].Id, Product2Id = testProd[3].Id, UnitPrice = customPrice, IsActive = true));
            }
            testPbe.add(new PricebookEntry(Pricebook2Id = testPb[2].Id, Product2Id = testProd[4].Id, UnitPrice =1200, IsActive = true));
            system.debug('testPbe:  '+ testPbe);
        	insert testPbe;
            system.debug('custom PBE:  '+testPbe[0]+'#'+testPbe[1]+'#'+testPbe[2]+'#'+testPbe[3]+'#'+testPbe[4]);
            
            
            //Create Accounts
            for(Integer i=1;i<=2;i++){
                testAcc.add(new Account(Name='Test Account Brew- '+i,NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='000596084'+i,
                                        Route_To_Market__c='Direct Only',Segment__c='0201',Pricebook_FinishedGoods__c=testPb[i-1].Id,Banner__c='B0001',
                                        FSM__c='FSM0045',Autoship_SBUX_Active__c=true,Auto_SBUX_Brew_Winter__c=true,SBUX_Brew_Only_Portion_Pack_Size__c='5 Oz.',
                                        Auto_SBUX_Brew_Venues__c=i));
            }
            system.debug('testAcc:  '+ testAcc);
            insert testAcc;
            system.debug('Accounts:  '+testAcc[0]+'#'+testAcc[1]);
            
            
            
        }
        
    }
    
    static testMethod void fetchPSSNaccOrderData(){
                
        List<Product2> lstProd=[SELECT Id,SAP_Ext_Id__c,Name,Basket__c FROM Product2];
        String productDetails='[{"Id":"'+lstProd[0].Id+'","SKU":"'+lstProd[0].SAP_Ext_Id__c+'","Name":"'+lstProd[0].Name+'","Basket":'+
            lstProd[0].Basket__c+',"Quantity":"2"},{"Id":"'+lstProd[2].Id+'","SKU":"'+lstProd[2].SAP_Ext_Id__c+'","Name":"'+
            lstProd[2].Name+'","Basket":'+lstProd[2].Basket__c+',"Quantity":"5"}]';
        system.debug('product at zero  :'+lstProd[0].Basket__c);
        system.debug('productDetails  :'+productDetails);
        
        List<Account> lstAcc=[SELECT Id,Banner__c,Name,NCP_Account_Status__c,Segment__c,Pricebook_FinishedGoods__c,SAP_Ext_ID__c FROM Account];
        String accountDetails='[{"accBanner":"'+lstAcc[0].Banner__c+'","accId":"'+lstAcc[0].Id+'","accName":"'+lstAcc[0].Name+'","accNCPStatus":"'+
            lstAcc[0].NCP_Account_Status__c+'","accSegment":"'+lstAcc[0].Segment__c+'","accUpdateStatus":"Success","fgPricebookId":"'+
            lstAcc[0].Pricebook_FinishedGoods__c+'","SAPID":"'+lstAcc[0].SAP_Ext_ID__c+'"},{"accBanner":"'+lstAcc[1].Banner__c+'","accId":"'+
            lstAcc[1].Id+'","accName":"'+lstAcc[1].Name+'","accNCPStatus":"'+lstAcc[1].NCP_Account_Status__c+'","accSegment":"'+
            lstAcc[1].Segment__c+'","accUpdateStatus":"Success","fgPricebookId":"'+lstAcc[1].Pricebook_FinishedGoods__c+'","SAPID":"'+
            lstAcc[1].SAP_Ext_ID__c+'"}]';
        system.debug('accountDetails  :'+accountDetails);
        
        String compField='true';
        String shipDate='2021-07-30';
        String uniquePOIdentifier='Chameleon';
        String shippingYear='2021';
        String orderDesc = 'Order Description'; //Added for NCPSL-18096
        String sapIdvsPonumber = '["0000787698#ponumber12"]'; //Added for NCPSL-18553
        
        Test.startTest();
        List<Object> temp= GenerateNaccReportPSSOreder.fetchPSSOrderData(productDetails,accountDetails);
        system.debug('temp  :'+temp);
        String pssObj = JSON.serialize(temp);
        system.debug('pssObj  :'+pssObj);
        GenerateNaccReportPSSOreder.orderCreation(pssObj,compField,shipDate,uniquePOIdentifier,shippingYear,sapIdvsPonumber,orderDesc);
        System.assertEquals(2, temp.Size());
        Test.stopTest();
    }

    
}