/*
@Author:-Yogita Pitla (E2E)
@Company:- Cognizant
@Date Created :- 30th Nov, 2023
@Description :- This is a TestDataFactory Class created for generating test Data for the test classes
@Modifition Dates :-  
*/


@isTest(seeAllData=false)
public class TestDataFactory
{
    
    /* Below function is written for creating a new Test Account Data */
    public static List<Account> createAccounts()
    {
        List<Account> accs= new List<Account>();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Pricebook2 standardPricebook2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        system.debug('ACCRTId' + accrtid);
        for(Integer i=0; i<5; i++)
        {
            Account a = new Account(Name='Test Account'+i,  DBA_Name__c='Tester', 
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    FSM__c= (Math.mod(i, 3) != 0) ? 'FSM9999' : 'FSM0028',
                                    FSM_End_Date__c= (Math.mod(i, 3) != 0) ? null : System.Today()+2,
                                    FSM_Start_Date__c= (Math.mod(i, 3) != 0) ? null : System.Today(),
                                    Route_To_Market__c='Direct Only',
                                    Banner__c='B0001',Brands__c='BR0004',Approved_For_Frapp__c=true,SAP_Ext_ID__c='1234'+i,BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account',RecordTypeId = AccRTId,Pricebook_TradeAssets__c=getStandardPriceBookId(),Pricebook_FinishedGoods__c=getStandardPriceBookId());
            accs.add(a);
        }
        if(accs.size()>0)
        {
            insert accs;
            List<AccountTeamMember> LstAccTeam= new List<AccountTeamMember>();
            
            Profile profileAdmin = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
            
            User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
            
            UserRole ur1 = new UserRole(Name = 'BDM');
            if(!test.isRunningTest()){
                System.runAs (thisUser) {
                    insert ur1;
                    
                    User usr1 = NCP_testUtilityClasses.createTestUser(ur1.Id, profileAdmin.Id, 'CPI', 'Integration');
                    insert usr1;
                    
                    UserRole ur2 = new UserRole(Name = 'ROS');
                    insert ur2;
                    User usr2 = NCP_testUtilityClasses.createTestUser(ur2.Id, profileAdmin.Id, 'Data Lake', 'Integration');
                    insert usr2;
                    
                    for(Account at:accs)
                    {
                        AccountTeamMember atm1 = new AccountTeamMember(AccountId=at.id,TeamMemberRole='BDM',UserId=usr1.id);
                        AccountTeamMember atm2 = new AccountTeamMember(AccountId=at.id,TeamMemberRole='ROS',UserId=usr2.id);
                        LstAccTeam.add(atm1);
                        LstAccTeam.add(atm2);
                    }
                }   } 
            insert LstAccTeam;
            return accs;
        }
        else
        {
            return null;
        }                 
    }
    
    
    
    public static User createTestUser(Id roleId, Id profID, String fName, String lName)
    {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        User tuser = new User(  firstname = fName,
                              lastName = lName,
                              email = uniqueName + '@test' + orgId + '.org',
                              Username = uniqueName + '@test' + orgId + '.org',
                              EmailEncodingKey = 'ISO-8859-1',
                              Alias = uniqueName.substring(18, 23),
                              TimeZoneSidKey = 'America/Los_Angeles',
                              LocaleSidKey = 'en_US',
                              LanguageLocaleKey = 'en_US',
                              ProfileId = profId,
                              UserRoleId = roleId);
        return tuser;
    }
    
    /* Below function is written for creating a new Test Product Data */
    
    public static List<Product2> createProducts(){
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        
        //Execute an update DML on the Pricebook2 record, to make IsStandard to true
        update standardPricebook;
        List<Product2> prd_s = new List<Product2>();
        Product2 p=new Product2(Name='Test Product', Description='Test Product 1', productCode='ABC',SAP_Ext_Id__c='B123456788',isActive=true);
        Product2 p2=new Product2(Name='Test Product2', Description='Test Product 2', productCode='ABCd',isActive=true);
        prd_s.add(p);
        prd_s.add(p2);
        if(prd_s.size()>0)
        {
            insert prd_s;
            return prd_s;
        }else{
            return null;
        }
        //Instantiate the Pricebook2 record with StandardPricebookId
        
    }
    public static List<Product2> createAssetProducts(){
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        update standardPricebook;
        List<Product2> prd_s = new List<Product2>();
        Product2 p=new Product2(Name='Test Product', Description='Test Product 5', ProductCode='ABC5',StockKeepingUnit='ABC5',IsActive=true,Material_Type__c='ZGNV');
        Product2 pd2=new Product2(Name='Test Product6', Description='Test Product 6', ProductCode='ABC6',StockKeepingUnit='ABC6',IsActive=true,Material_Type__c='ZGNV'); 
        prd_s.add(p);
        prd_s.add(pd2);
        if(prd_s.size()>0)
        {
            insert prd_s;
            system.debug('sku'+p.ProductCode);
            return prd_s;
        }else{
            return null;
        }
        //Instantiate the Pricebook2 record with StandardPricebookId
        
    }
    
    // Creating Test Baskets for PriceBookServices Test Class
    public static List<Product2> createBaskets(){
        
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true,Account_DistributionChannel_ExtID__c='29739+FG');
        
        //Execute an update DML on the Pricebook2 record, to make IsStandard to true
        update standardPricebook;
        List<Product2> prd_s = new List<Product2>();
        Product2 p=new Product2(Name='Basket Test Frapuccino', Description='Test Product 6',SAP_Ext_Id__c='B000000001',Basket__c=true, productCode='B000000001',isActive=true,Material_Type__c='FERT');
        Product2 p2=new Product2(Name='Basket Test Coffee', Description='Test Product 2',SAP_Ext_Id__c='B000000002',Basket__c=true, productCode='B000000002',isActive=true,Material_Type__c ='ZGNV');
        
        prd_s.add(p);
        prd_s.add(p2);
        if(prd_s.size()>0)
        {
            insert prd_s;
            
            List<Product2> allPrds = createProducts();
            List<NCP_Basket_Product__c> n1s = new List<NCP_Basket_Product__c>();
            NCP_Basket_Product__c  n1 =  new NCP_Basket_Product__c(Basket_Name__c = prd_s[0].Id, Product_Name__c = allPrds[0].Id, Quantity__c  = 6);
            NCP_Basket_Product__c  n2 = new NCP_Basket_Product__c(Basket_Name__c = prd_s[1].Id, Product_Name__c = allPrds[1].Id, Quantity__c  = 6);
            n1s.add(n1);
            n1s.add(n2);
            
            insert n1s;
            return prd_s;
        }else{
            return null;
        }
        //Instantiate the Pricebook2 record with StandardPricebookId
        
    } 
    
    
    /* Below function is written for creating a new Test PriceBookEntry Data */
    
    public static List<PriceBookEntry> createPriceBookEntries(Id pId)
    {
        /*Call the funtion for getting  Standard Price Book Id */
        Id spId = getStandardPriceBookId();
        List<PricebookEntry> pes=new List<PricebookEntry>();
        PricebookEntry standardPrice = new PricebookEntry();
        List<PricebookEntry> pe1=[SELECT Pricebook2Id,UnitPrice,Product2Id, Id FROM PricebookEntry where  Pricebook2Id=:spId AND Product2Id=:pId AND IsActive = true LIMIT 1];
        
        System.debug('----------------'+pe1.size());
        System.debug('----------------'+pe1[0].Id);
        IF(pe1.size()==0){
            standardPrice.Pricebook2Id = spId;
            standardPrice.Product2Id = pId;
            standardPrice.UnitPrice = 1;
            standardPrice.IsActive = true;
            standardPrice.UseStandardPrice = false;
            pes.add(standardPrice);
            
            if(pes.size()>0)
            {
                insert pes;
                return pes;
            }else{
                return null;
            }
        }
        return pe1;
    }
    
    
    /* Below function is written for creating a new Test Order data with SAP Order number */
    
    public static List<Order> createOrdersWithSAPOrderNumber(Id aId){
        
        List<Order> ods=new List<Order>();
        ods.add(new Order(Name='Test Order', status='Draft',EffectiveDate=System.Today(),
                          EndDate=System.today()+6, AccountId=aId , PriceBook2Id= getStandardPriceBookId(),
                          SAP_Ext_Id__c='7676891'));
        
        if(ods.size()>0)
        {
            insert ods;
            return ods;
        }else{
            return null;
        }
    }
    public static List<Order> createTAROrders(Id aId){
        
        List<Order> ods=new List<Order>();
        ods.add(new Order(Name='Test Order4', status='Draft',EffectiveDate=System.Today(),
                          EndDate=System.today()+6, AccountId=aId , PriceBook2Id= getStandardPriceBookId(),
                          SAP_Ext_Id__c='7676891',Type='TA_Retrieval'));
        
        if(ods.size()>0)
        {
            insert ods;
            return ods;
        }else{
            return null;
        }
    }
    
    /* Below function is written for creating a new Test Order data without SAP Order number */
    
    public static List<Order> createOrdersWithOutSAPOrderNumber(Id aId){
        
        List<Order> ods=new List<Order>();
        ods.add(new Order(Name='Test Order3', status='Draft',EffectiveDate=System.Today(),
                          EndDate=System.today()+6, AccountId=aId , PriceBook2Id= getStandardPriceBookId()
                         ));
        ods.add(new Order(Name='Test Order2', status='Draft',EffectiveDate=System.Today(),
                          EndDate=System.today()+6, AccountId=aId , PriceBook2Id= getStandardPriceBookId()
                         ));
        
        if(ods.size()>0)
        {
            insert ods;
            return ods;
        }else{
            return null;
        }
    }
    public static List<Order> createOrdersWithOutSAPOrderNumberType(Id aId){
        
        List<Order> ods=new List<Order>();
        ods.add(new Order(Name='Test Order5', status='Draft',EffectiveDate=System.Today(),type='Finished_Goods',
                          EndDate=System.today()+6, AccountId=aId , PriceBook2Id= getStandardPriceBookId()
                         ));
        
        if(ods.size()>0)
        {
            insert ods;
            return ods;
        }else{
            return null;
        }
    }
    
    public static List<Opportunity> createOpportunities(Id aId, Id pId){   
        
        List<Opportunity> qts=new List<Opportunity>();
        qts.add(new Opportunity(Name='Test Opp', Amount=1000,AccountId=aId,Pricebook2Id=pId, StageName='Target',CloseDate=System.today()
                               ));
        
        if(qts.size()>0)
        {
            insert qts;
            return qts;
        }else{
            return null;
        }
    }
    public static List<Quote> createQuotes(Id oId,Id aId){
        Id spId=getStandardPriceBookId();
        List<Quote> qts=new List<Quote>();
        List<RecordType> recType=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        qts.add(new Quote(Name='Test Quote', status='Draft', RecordTypeId=recType[0].Id,Representative_Account__c=aId, OpportunityId=oId, PriceBook2Id=spId
                         ));
        
        if(qts.size()>0)
        {
            insert qts;
            return qts;
        }else{
            return null;
        }
    }
    
    public static List<Quote> createQuotesWithPricebook(Id oId,Id aId, Id spId){
        List<Quote> qts=new List<Quote>();
        List<RecordType> recType=[Select Id, DeveloperName from RecordType where DeveloperName='Quote_Finished_Goods'];
        qts.add(new Quote(Name='Test Quote', status='Draft', RecordTypeId=recType[0].Id,Representative_Account__c=aId, OpportunityId=oId, PriceBook2Id=spId,NCP_Quote_Error_Log__c='Test error'
                         ));
        
        if(qts.size()>0)
        {
            insert qts;
            return qts;
        }else{
            return null;
        }
    }
    
    /*returns the satndardPricebookId for an Org specifically */
    
    private static Id getStandardPriceBookId()
    {
        return Test.getStandardPricebookId();
    }
    public static List<Related_Account__c> createRelatedAccounts(Id aId){   
        
        List<Related_Account__c> rts=new List<Related_Account__c>();
        Id RelAcc_BillTo_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Onboarding_Bill_To').getRecordTypeId();
        
        rts.add(new Related_Account__c(Primary_Account__c=aId,RecordTypeId = RelAcc_BillTo_RTId));
        
        if(rts.size()>0)
        {
            insert rts;
            return rts;
        }else{
            return null;
        }
    } 
    
    /*Returns Proforma*/
    public static List<Proforma__c> createProforma(Id oppId, String dealType, String newOrExisting){   
        List<Proforma__c> proformaList = new List<Proforma__c>();
        proformaList.add(new Proforma__c(Opportunity__c = oppId, Deal_Type__c = dealType,New_or_Existing_Customer__c=newOrExisting,
                                         Deal_Term__c = '1'));
        insert proformaList;
        return proformaList;
    }
    
    /*Returns Proforma Revenue Calculator*/
    public static List<Revenue_Calculator__c> createProformaRevenueCal(Id OppId, Id ProformaId, String newOrExisting){   
        List<Revenue_Calculator__c> revenueCalList = new List<Revenue_Calculator__c>();
        Id recordTypeId = Schema.SObjectType.Revenue_Calculator__c.getRecordTypeInfosByName().get('Proforma Revenue Calculator').getRecordTypeId();
        revenueCalList.add(new Revenue_Calculator__c(Est_1st_Yr_Revenue_Equipment__c = 12002,Est_1st_Yr_Revenue_Loan__c=1726,Frappuccino_Units_cups_per_day__c=20,
                                                     K_Cup_Units_cases_per_week__c=20,Non_Dairy_Units_cups_per_day__c=20,Operational_Days_Per_Week__c=7,
                                                     Operational_Weeks_Per_Year__c=52,Opportunity_Name__c=OppId,Other_dollars_per_week__c=7637,Paper__c='Yes',
                                                     Primary_Revenue_Calculator__c=false,Proforma_Name__c=proformaId,RecordTypeId=recordTypeId,Refreshers_Units_cups_per_day__c=20,
                                                     SBC_K_Cup_Units_cases_per_week__c=23,SBC_Units_lbs_per_week__c=342,SBUX_Cold_Brew_Concentrate_cups_per_day__c=2343,
                                                     SBUX_Cold_Brew_Powder_cups_per_day__c=23,SBUX_Units_lbs_per_week__c=23,Syrups_Sauces_Units_cups_esp_per_day__c=23,
                                                     Teavana_Cold_Units_gallons_per_day__c=23,Teavana_Hot_Units_cups_per_day__c=23));
        if(newOrExisting == 'Existing'){
            revenueCalList[0].Yr_Revenue_Equipment__c=38674;
            revenueCalList[0].Yr_Revenue_Frappuccino__c=34533;
            revenueCalList[0].Yr_Revenue_Loan__c=756533;
            revenueCalList[0].Yr_Revenue_Non_Dairy__c=65634;
            revenueCalList[0].Yr_Revenue_Other__c=86374;
            revenueCalList[0].Yr_Revenue_Paper__c=86533;
            revenueCalList[0].Yr_Revenue_Refreshers__c=766565;
            revenueCalList[0].Yr_Revenue_SBC_K_Cup__c=77656;
            revenueCalList[0].Yr_Revenue_SBUX_K_Cup__c=76565;
            revenueCalList[0].Yr_Revenue_SBUXColdBrew_Conc__c=98676;
            revenueCalList[0].SBC_Annual_Pounds__c=2345;
            revenueCalList[0].Yr_Revenue_SBUXColdBrew_Pwdr__c=86767;
            revenueCalList[0].Yr_Revenue_Syrups_Sauces__c=86767;
            revenueCalList[0].SBUX_Annual_Pounds__c=343;
            revenueCalList[0].Yr_Revenue_Teavana_Cold__c=86334;
            revenueCalList[0].Yr_Revenue_Teavana_Hot__c=97837;
            revenueCalList[0].Yr_Revenue_SBC__c = 0;
            revenueCalList[0].Yr_Revenue_SBUX__c = 0;
        }
        insert revenueCalList;
        return revenueCalList;
    }
    
    /*Returns Deal*/
    public static List<Deal__c> createDeal(Id proformaId, String newOrExisting){  
        List<Deal__c> dealList = new List<Deal__c>();
        Map<String,Id> recordTypeNamevsID = new Map<String,Id>();
        For(RecordType rt : [Select Id, Name from RecordType Where Name Like '%Deal']){
            recordTypeNamevsID.put(rt.Name,rt.Id);
        }
        dealList.add(new Deal__c(Proforma__c = proformaId,recordTypeId = recordTypeNamevsID.get('New Deal')));
        if(newOrExisting == 'Existing'){
            dealList.add(new Deal__c(Proforma__c = proformaId,recordTypeId = recordTypeNamevsID.get('Existing Deal')));   
        }
        insert dealList;
        return dealList;
    }
    /*Returns Finance Constants Records*/
    public static List<Finance_Constants__c> createFinanceConstants(String dealType){ 
        List<Finance_Constants__c> constantList = new List<Finance_Constants__c>();
        Finance_Constants__c sbux = new Finance_Constants__c();
        sbux.Name = 'SBUX '+dealType;
        sbux.FS_Core__c = 11.2;
        sbux.FS_Specialty__c = 12.3;
        if(dealType == 'FS'){
            sbux.FS_Limited__c = 15.4;
        } else {
            sbux.FS_Limited__c = 0;
        }
        constantList.add(sbux);
        Finance_Constants__c sbc = new Finance_Constants__c();
        sbc.Name = 'SBC '+dealType;
        sbc.FS_Core__c = 11.2;
        sbc.FS_Specialty__c = 12.3;
        sbc.FS_Limited__c = 0;
        constantList.add(sbc);
        insert constantList;
        return constantList;
    }
    
    /*Returns Revenue Growth Records Trade Records*/
    public static List<Revenue_Growth__c> createRevenueGrowth(Id dealId, String recordTypeName){  
        List<Revenue_Growth__c> revenueGrowthList = new List<Revenue_Growth__c>();
        Id recordTypeId = [Select Id from RecordType Where Name = :recordTypeName].Id;
        Revenue_Growth__c revenueGrowthRecord;
        for(Proforma_Product_Type__mdt mdt : [Select MasterLabel, Product_Mix__c from Proforma_Product_Type__mdt 
                                                               where Active__c = true]) {
                revenueGrowthRecord = new Revenue_Growth__c();
                revenueGrowthRecord.Product_Category__c = mdt.MasterLabel;
                revenueGrowthRecord.Compound_type__c = mdt.Product_Mix__c;
                Decimal value = 0;
                if(recordTypeName.contains('New')){                        
                    if(mdt.MasterLabel == 'SBUX'){
                        value = 2878;
                    } else if(mdt.MasterLabel == 'SBC'){
                        value = 878;
                    } else if(mdt.MasterLabel == 'Paper'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'Other'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'Teavana'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'Beverage'){
                        value = 233784;
                    } else if(mdt.MasterLabel == 'SBUX KCup'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'SBC KCup'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'Equipment'){
                        value = 83784;
                    } else if(mdt.MasterLabel == 'SBUX Cold Brew'){
                        value = 83784;
                    }
                    revenueGrowthRecord.Yr_1__c = value;
                    revenueGrowthRecord.Yr_2_Growth_over_Yr_1__c = 0;
                    revenueGrowthRecord.Yr_3_Growth_over_Yr_2__c = 0;
                    revenueGrowthRecord.Yr_4_Growth_over_Yr_3__c = 0;
                    revenueGrowthRecord.Yr_5_Growth_over_Yr_4__c = 0;
                } else {
                    system.debug('Existing Deal-->'+mdt.Product_Mix__c);
                    if(mdt.Product_Mix__c == 'Coffee'){
                        if(mdt.MasterLabel == 'SBUX'){  
                            value = 939;
                        } else if(mdt.MasterLabel == 'SBC'){
                            value = 245;
                        }
                        revenueGrowthRecord.Annual_LBS__c = (value!=null? value: 0);
                        revenueGrowthRecord.Avg_Weekly_LBS__c = revenueGrowthRecord.Annual_LBS__c/52;
                    } else if(mdt.Product_Mix__c == 'Non Coffee'){
                        revenueGrowthRecord.Annual_Revenue__c = 0;
                        if(mdt.MasterLabel == 'Paper'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'Other'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'Teavana'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'Beverage'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'SBUX KCup'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'SBC KCup'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'Equipment'){
                            value = 83784;
                        } else if(mdt.MasterLabel == 'SBUX Cold Brew'){
                            value = 83784;
                        } 
                        system.debug('Annual_Revenue__c'+value);
                        revenueGrowthRecord.Annual_Revenue__c = value;                            
                    }
                }
                if(mdt.Product_Mix__c == 'Coffee'){                
                    revenueGrowthRecord.Core__c = 80;
                    revenueGrowthRecord.Specialty__c = 10;
                    revenueGrowthRecord.Limited__c = 10;                      
                    revenueGrowthRecord.Core_Listpricing__c = 14.20;
                    revenueGrowthRecord.Specialty_Listpricing__c = 14.95;
                    revenueGrowthRecord.Limited_Listpricing__c = 15.95;
                    revenueGrowthRecord.Core_Discountedpricing__c = 12.78;
                    revenueGrowthRecord.Specialty_Discountedpricing__c = 13.46;
                    revenueGrowthRecord.Limited_Discountedpricing__c = 14.36;
                    revenueGrowthRecord.Weighted_Avg_Discountedpricing__c = 12.92;
                    revenueGrowthRecord.Weighted_Avg_Listpricing__c = 14.35;
                }
                revenueGrowthRecord.Deal__c = dealId;
                revenueGrowthRecord.RecordTypeId = recordTypeId;
                RevenueGrowthList.add(revenueGrowthRecord);
            }
        insert revenueGrowthList;
        return revenueGrowthList;
    }
    
    /*Returns Customer Trade Records*/
    public static List<Customer_Trade__c> createCustomerTrade(Id proformaId){  
        List<Customer_Trade__c> custTradeList = new List<Customer_Trade__c>();
        Map<String,Id> recordTypeNamevsID = new Map<String,Id>();
        for(RecordType rt : [Select Id, Name from RecordType Where Name Like '%Customer Trade%']){
            recordTypeNamevsID.put(rt.Name,rt.Id);
        }
        Id recordTypeId;
        for(Deal__c deal: [Select id,recordType.Name from Deal__c where Proforma__c =:proformaId]){
            recordTypeId = recordTypeNamevsID.get(deal.RecordType.name+' Customer Trade');            
            Customer_Trade__c sbux = new Customer_Trade__c();
            sbux.Product_Category__c = 'SBUX';
            sbux.Proposed_Discount_Off_List__c = 10;
            sbux.Coffee_Volume_Rebate_R_G_Lb__c =1978;
            sbux.Teavana_Rebate_of_NPS__c =7633;
            sbux.Non_Coffee_Rebate_of_NPS__c = 12;
            sbux.Contract_Marketing_Support_of_NPS__c = 7633;
            sbux.Contract_Marketing_Support_R_G_Lb__c = 8783;
            sbux.Contract_Marketing_Year_1__c =8648;
            sbux.Contract_Marketing_Ongoing_Annual__c =8648;
            sbux.Equipment_Allowance_R_G_Lb__c =8648;
            sbux.equipment_Allowance_Year_1__c =8648;
            sbux.Equipment_Allowance_Ongoing_Annual__c =8648;
            sbux.RecordTypeId = recordTypeId;
            sbux.deal__c = deal.Id;
            custTradeList.add(sbux);
            Customer_Trade__c sbc = new Customer_Trade__c();
            sbc.Product_Category__c = 'SBC';
            sbc.Proposed_Discount_Off_List__c = 10;            
            sbc.Coffee_Volume_Rebate_R_G_Lb__c =1978;
            sbc.Teavana_Rebate_of_NPS__c =7633;
            sbc.Non_Coffee_Rebate_of_NPS__c = 12;
            sbc.Contract_Marketing_Support_of_NPS__c = 7633;
            sbc.Contract_Marketing_Support_R_G_Lb__c = 8783;
            sbc.Contract_Marketing_Year_1__c =8648;
            sbc.Contract_Marketing_Ongoing_Annual__c =8648;
            sbc.Equipment_Allowance_R_G_Lb__c =8648;
            sbc.equipment_Allowance_Year_1__c =8648;
            sbc.Equipment_Allowance_Ongoing_Annual__c =8648;
            sbc.RecordTypeId = recordTypeId;
            sbc.deal__c = deal.Id;
            custTradeList.add(sbc);
        }
        insert custTradeList;
        return custTradeList;
    }
            
    /*Returns Customer Trade Records*/
    public static List<Loaned_Equipment_Investment__c> createnewLoanEquipment(Id dealId, String recordTypeName){  
        List<Loaned_Equipment_Investment__c> loanList = new List<Loaned_Equipment_Investment__c>();
        Id recordTypeId = [Select Id, Name from RecordType Where Name = :recordTypeName].id;
        Loaned_Equipment_Investment__c rec = new Loaned_Equipment_Investment__c();
        rec.Total_Investment_SBUX_SBC_Year_1__c = 83874;
        rec.Total_Investment_SBUX_SBC_Year_2__c = 83874;
        rec.Total_Investment_SBUX_SBC_Year_3__c = 83874;
        rec.Total_Investment_SBUX_SBC_Year_4__c = 83874;
        rec.Total_Investment_SBUX_SBC_Year_5__c = 83874;
        rec.deal__c = dealId;
        loanList.add(rec);
        insert loanList;
        return loanList;
    }
    
     /*Returns Customer Trade Records*/
    public static List<Asset> createTradeAssets(Id accId, String nestleSerialNo, List<Product2> prodList){  
        List<Asset> assetList = new List<Asset>();
        Asset tradeAsset;
        for(Integer i = 0; i < prodList.size(); i++) {
            assetList.add(new Asset( Name= 'test'+i, AccountId = accId, Product2Id = prodList[i].Id,
                                         Nestle_Serial_Number__c = 'b2c001770'+i, 
                                         Manufacture_Serial_Number__c = 'b2c001770'+i, Manufacturer__c = 'Serenade'));          
        }
        if(assetList.size()>0){
            insert assetList;
            return assetList;
        } else {
            return null;
        }        
        
    }
    
    public static List<Product2> createProduct(Integer numProducts) {
        List<Product2> productList = new List<Product2>();
        for(Integer i = 1; i <= numProducts; i++) {
            Product2 objProduct = new Product2(); 
            objProduct.Name = ' Test Product'+ i;
            objProduct.Description='Test Product Entry For Product';
            objProduct.productCode = '0273892894'+ i +'FG';
            objProduct.SAP_Ext_Id__c = '0273892894'+ i +'FG';
            objProduct.Base_UoM__c = 'USD';
            objProduct.Sales_UoM__c = 'IEA';
            objProduct.IsActive = true;
            productList.add(objProduct);
        }
        return productList;
    }
    
    public static List<Pricebook2> createPricebook(Integer numPricebooks) {
        List<Pricebook2> priceList = new List<Pricebook2>();
        for(Integer i = 1; i <= numPricebooks; i++) {
            Pricebook2 objPricebook = new Pricebook2(); 
            objPricebook.Name = 'Basket Test Frapuccino'+ i;
            objPricebook.Description = 'Test Product 6';
            objPricebook.Account_DistributionChannel_ExtID__c = 'P000001001'+ i + 'FG';
            objPricebook.IsActive = true;
            priceList.add(objPricebook);
        }
        return priceList;
    }
    
    public static List<PricebookEntry_Staging__c> createPricebookEntryStaging(Integer numPricebooks) {
        List<PricebookEntry_Staging__c> pricebookEntryList = new List<PricebookEntry_Staging__c>();
        for(Integer i = 1; i <= numPricebooks; i++) {
            PricebookEntry_Staging__c objPricebookEntry = new PricebookEntry_Staging__c(); 
            objPricebookEntry.Pricebook2Id__c = 'P000001001'+ i + 'FG';
            objPricebookEntry.Product2Id__c = '0273892894'+ i +'FG';
            objPricebookEntry.Account_DisChan_Product2_ExtID__c = '56754367'+ i;
            objPricebookEntry.Base_Price__c = 20;
            objPricebookEntry.IsActive__c = true;
            objPricebookEntry.Percent__c = 10;
            objPricebookEntry.Currency__c = 'USD';
            objPricebookEntry.Sales_UnitOfMeasure__c = 'IEA';
            objPricebookEntry.IsProcessed__c = false;
            objPricebookEntry.isLatest__c = true;
            objPricebookEntry.IsDuplicate__c = false;
            pricebookEntryList.add(objPricebookEntry);
        }
        return pricebookEntryList;
    }
    
    public static List<PricebookEntry> createPricebookEntry(Integer numEntry, Id pricebookId, Id productId) {
        List<PricebookEntry> pricebookEntryList = new List<PricebookEntry>();
        for(Integer i = 1; i <= numEntry; i++) {
            PricebookEntry objPricebookEntry = new PricebookEntry(); 
            objPricebookEntry.Pricebook2Id = Test.getStandardPricebookId();
            objPricebookEntry.Product2Id = productId;
            objPricebookEntry.Account_DisChan_Product2_ExtID__c = '56754367'+ i;
            objPricebookEntry.Base_Price__c = 20;
            objPricebookEntry.Percent__c = 10;
            objPricebookEntry.Currency__c = 'USD';
            objPricebookEntry.UnitPrice = 10.35;
            objPricebookEntry.Sales_UnitOfMeasure__c = 'IEA';
            objPricebookEntry.IsActive = true;
            pricebookEntryList.add(objPricebookEntry);
        }
        return pricebookEntryList;
    }
    
    public static List<Account> accountOnboardingTracker()
    {
        List<Account> accs= new List<Account>();
        Pricebook2 standardPricebook = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Pricebook2 standardPricebook2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
        system.debug('ACCRTId' + accrtid);
        for(Integer i=0; i<1; i++)
        {
            Account a = new Account(Name='Test Account'+i,  DBA_Name__c='Tester', 
                                    Price_Group__c='UJ',
                                    Segment__c='0611',
                                    IndustryCode__c='061113',
                                    FSM__c= (Math.mod(i, 3) != 0) ? 'FSM9999' : 'FSM0028',
                                    FSM_End_Date__c= (Math.mod(i, 3) != 0) ? null : System.Today()+2,
                                    FSM_Start_Date__c= (Math.mod(i, 3) != 0) ? null : System.Today(),
                                    Route_To_Market__c='Direct Only',
                                    Banner__c='B0001',Brands__c='BR0004',Approved_For_Frapp__c=true,SAP_Ext_ID__c='1234'+i,BillingStreet='TestSAP Street',
                                    Account_Type__c='SAP Account',RecordTypeId = AccRTId,Pricebook_TradeAssets__c=getStandardPriceBookId(),Pricebook_FinishedGoods__c=getStandardPriceBookId());
            accs.add(a);
        }
        if(accs.size()>0)
        {
            insert accs;
            List<AccountTeamMember> LstAccTeam= new List<AccountTeamMember>();
            
            Profile profileAdmin = [SELECT Id FROM Profile where Name='System Administrator' LIMIT 1];
            
            User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
            
            UserRole ur1 = new UserRole(Name = 'BDM');
            if(!test.isRunningTest()){
                System.runAs (thisUser) {
                    insert ur1;
                    
                    User usr1 = NCP_testUtilityClasses.createTestUser(ur1.Id, profileAdmin.Id, 'CPI', 'Integration');
                    insert usr1;
                    
                    UserRole ur2 = new UserRole(Name = 'ROS');
                    insert ur2;
                    User usr2 = NCP_testUtilityClasses.createTestUser(ur2.Id, profileAdmin.Id, 'Data Lake', 'Integration');
                    insert usr2;
                    
                    for(Account at:accs)
                    {
                        AccountTeamMember atm1 = new AccountTeamMember(AccountId=at.id,TeamMemberRole='BDM',UserId=usr1.id);
                        AccountTeamMember atm2 = new AccountTeamMember(AccountId=at.id,TeamMemberRole='ROS',UserId=usr2.id);
                        LstAccTeam.add(atm1);
                        LstAccTeam.add(atm2);
                    }
                }   } 
            insert LstAccTeam;
            return accs;
        }
        else
        {
            return null;
        }                 
    }
}