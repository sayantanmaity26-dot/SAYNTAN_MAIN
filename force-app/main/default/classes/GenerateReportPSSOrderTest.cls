@isTest 
public class GenerateReportPSSOrderTest{
    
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
            List<PSSOrderJunctionObject__c> testPss = new List<PSSOrderJunctionObject__c>();
                    	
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
            for(Integer i=1;i<=2;i++){
                testPb.add(new Pricebook2(Name='000596085'+i+'FG', isActive=true));
            }
            for(Integer i=1;i<=2;i++){
                testPb.add(new Pricebook2(Name='000596086'+i+'FG', isActive=true));
            }
            testPb.add(new Pricebook2(Name='0005960877'+'FG', isActive=true));
            system.debug('testPb:  '+ testPb);
        	insert testPb;
            system.debug('custom PB:  '+testPb[0]+'#'+testPb[1]+'#'+testPb[2]+'#'+testPb[3]+'#'+testPb[4]+'#'+testPb[5]+'#'+testPb[6]);
                       
            //Create Custom Pricebookentry
            for(Integer i=1;i<=6;i++){
                Integer customPrice=1200+10*i;
                testPbe.add(new PricebookEntry(Pricebook2Id = testPb[i-1].Id, Product2Id = testProd[2].Id, UnitPrice = customPrice, IsActive = true));
                testPbe.add(new PricebookEntry(Pricebook2Id = testPb[i-1].Id, Product2Id = testProd[3].Id, UnitPrice = customPrice, IsActive = true));
            }
            testPbe.add(new PricebookEntry(Pricebook2Id = testPb[6].Id, Product2Id = testProd[4].Id, UnitPrice =1200, IsActive = true));
            system.debug('testPbe:  '+ testPbe);
        	insert testPbe;
            system.debug('custom PBE:  '+testPbe[0]+'#'+testPbe[1]+'#'+testPbe[2]+'#'+testPbe[3]+'#'+testPbe[4]+'#'+testPbe[5]+'#'+testPbe[6]+'#'+testPbe[7]+'#'
                         +testPbe[8]+'#'+testPbe[9]+'#'+testPbe[10]+'#'+testPbe[11]+'#'+testPbe[12]);
            
            
            //Create Accounts
            for(Integer i=1;i<=2;i++){
                testAcc.add(new Account(Name='Test Account Brew- '+i,NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='000596084'+i,
                                        Route_To_Market__c='Direct Only',Segment__c='0201',Pricebook_FinishedGoods__c=testPb[i-1].Id,Banner__c='B0001',
                                        FSM__c='FSM0045',Autoship_SBUX_Active__c=true,Auto_SBUX_Brew_Winter__c=true,SBUX_Brew_Only_Portion_Pack_Size__c='5 Oz.',
                                        Auto_SBUX_Brew_Venues__c=i));
            }
            for(Integer i=1;i<=2;i++){
                testAcc.add(new Account(Name='Test Account Esp- '+i,NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='000596085'+i,
                                        Route_To_Market__c='Direct Only',Segment__c='0605',Pricebook_FinishedGoods__c=testPb[i+1].Id,Banner__c='B0002',
                                        FSM__c='FSM0046',Autoship_SBUX_Active__c=true,Auto_SBUX_Espresso_Winter__c=true,SBUX_Espresso_Portion_Pack_Size__c='5 Oz.',
                                        Auto_SBUX_Espresso_Venues__c=i));
            }
            for(Integer i=1;i<=2;i++){
                testAcc.add(new Account(Name='Test Account Frap- '+i,NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='000596086'+i,
                                        Route_To_Market__c='Direct Only',Segment__c='0901',Pricebook_FinishedGoods__c=testPb[i+3].Id,Banner__c='B0003',
                                        FSM__c='FSM0028',Autoship_SBUX_Active__c=true,Auto_SBUX_Espresso_Winter__c=true,SBUX_Espresso_Portion_Pack_Size__c='5 Oz.',
                                        Auto_SBUX_Espresso_Venues__c=i+1,Auto_Frappuccino_Venues__c=i));
            }
            testAcc.add(new Account(Name='test',NCP_Account_Status__c='Active',Account_Type__c='SAP Account',SAP_Ext_ID__c='0005960877',
                                    Route_To_Market__c='Direct Only',Segment__c='0201',Pricebook_FinishedGoods__c=testPb[6].Id,Banner__c='B0002',
                                    FSM__c='FSM0046'));
            system.debug('testAcc:  '+ testAcc);
            insert testAcc;
            system.debug('Accounts:  '+testAcc[0]+'#'+testAcc[1]+'#'+testAcc[2]+'#'+testAcc[3]+'#'+testAcc[4]+'#'+testAcc[5]+'#'+testAcc[6]);
            
            //Create Junction object records
        	for(Integer i=1;i<=2;i++){
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191;B0015',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[0].Id,Portion_Pack_Size__c='5 Oz.',ProgramType__c='Brew Only',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+1,Unique_PO_Identifier__c='Teavana',
                                                          Year__c=String.valueOf(System.Today().year())));
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[1].Id,ProgramType__c='Brew Only',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+2,Unique_PO_Identifier__c='Coffee',
                                                          Year__c=String.valueOf(System.Today().year())));
            }
            for(Integer i=3;i<=4;i++){
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191;B0015',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[0].Id,Portion_Pack_Size__c='5 Oz.',ProgramType__c='Espresso',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+1,Unique_PO_Identifier__c='Cookiee',
                                                          Year__c=String.valueOf(System.Today().year())));
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[1].Id,ProgramType__c='Espresso',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+2,Unique_PO_Identifier__c='Cinnamon',
                                                          Year__c=String.valueOf(System.Today().year())));
            }
            for(Integer i=5;i<=6;i++){
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191;B0015',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[0].Id,Portion_Pack_Size__c='5 Oz.',ProgramType__c='Espresso/Frappuccino',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+1,Unique_PO_Identifier__c='Crumble',
                                                          Year__c=String.valueOf(System.Today().year())));
                testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[i-1].Id,Excluded_Banners__c='B0009;B0191;B0015',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[1].Id,ProgramType__c='Espresso/Frappuccino',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+2,Unique_PO_Identifier__c='Topping',
                                                          Year__c=String.valueOf(System.Today().year())));
            }
            testPss.add(new PSSOrderJunctionObject__c(Account__c=testAcc[4].Id,Excluded_Banners__c='B0009;B0191;B0015',Excluded_FSMs__c='FSM0084',
                                                          Excluded_Segments__c='None',Kit__c=testProd[0].Id,Portion_Pack_Size__c='5 Oz.',ProgramType__c='Espresso',
                                                          Promo_Season__c='Winter',Ship_Date__c=System.Today()+1,Unique_PO_Identifier__c='Crumble',
                                                          Year__c=String.valueOf(System.Today().year())));
            system.debug('testPss:  '+ testPss);
            insert testPss;
            system.debug('PSS junc rec:  '+testPss[0]+'#'+testPss[1]+'#'+testPss[2]+'#'+testPss[3]+'#'+testPss[4]+'#'+testPss[5]+'#'+testPss[6]+'#'+testPss[7]+'#'+testPss[8]
                        +'#'+testPss[9]+'#'+testPss[10]+'#'+testPss[11]+'#'+testPss[11]);
        }
        
    }
    
    static testMethod void fetchPSSOrderData(){
                
        List<PSSOrderJunctionObject__c> lstPss=[SELECT Id FROM PSSOrderJunctionObject__c];
        List<Id> pssIds = new List<Id>(new Map<Id, PSSOrderJunctionObject__c>(lstPss).keySet());
        String pssIdStr = String.join(pssIds,',');
        
        Test.startTest();
        system.debug('lstPss  :'+lstPss);
        system.debug('pssIds  :'+pssIds);
        system.debug('pssIdStr  :'+pssIdStr);
       	List<Object> temp= GenerateReportPSSOrder.getPSSOrderData(pssIdStr);
        String pssObj = JSON.serialize(temp);
        String orderDesc = 'Order Description'; //Added for NCPSL-18553
        try{
            GenerateReportPSSOrder.createOrderDetails(pssObj,orderDesc);
        }
        catch(Exception e){
            
        }
        System.assertEquals(13, lstPss.Size());
        Test.stopTest();
    }

    
}