public without sharing class CalculateProformaDetailPNLController {
    
    Public Static Map<String,sObject> newDealRevGrwthCofMap = new Map<String,sObject>();
    Public Static Map<String,sObject> newDealRevGrwthNonCofMap = new Map<String,sObject>();
    Public Static Map<String,sObject> exDealRevGrwthCofMap = new Map<String,sObject>();
    Public Static Map<String,sObject> exDealRevGrwthNonCofMap = new Map<String,sObject>();
    Public Static Map<String,sObject> newDealcustTradeMap = new Map<String,sObject>();
    Public Static Map<String,sObject> exDealcustTradeMap = new Map<String,sObject>();
    Public Static Map<String,String> productMap = new Map<String,String>();            
    Public Static Map<String,decimal> productVsFixedExp = new Map<String,decimal>();
    Public Static String dealType;
    Public Static Integer dealTerm;
    Public Static String routeMarket;
    Public Static Boolean isNew = false;
    Public Static String profmId;    
    Public Static Map<String,Detail_P_L_Projection__c> productVsSalesMap = new Map<String,Detail_P_L_Projection__c>();
    Public Static Map<String,Detail_P_L_Projection__c> recordToProcessMap = new  Map<String,Detail_P_L_Projection__c> ();
    public static Map<String, Decimal> yearToDivisions = new  Map<String,Decimal> ();
                                                                                          
    public static Map<String,sObject> getRecords(String objectName, String dealId, Boolean newDeal, Boolean coffeeMix){
        Map<String,sobject> recordMap = new Map<String,sobject>();
        if(objectName != null ){
            if(objectName == 'Revenue_Growth__c'){
                List<Revenue_Growth__c> revenueGrwthList = new List<Revenue_Growth__c>();
                if(coffeeMix){
                    revenueGrwthList = ProformaDetailPNLFormulaFactory.getRevenueGrowthRecords('Coffee',dealId);
                } else {                    
                    revenueGrwthList = ProformaDetailPNLFormulaFactory.getRevenueGrowthRecords('Non Coffee',dealId);
                }
                
                for(Revenue_Growth__c rg : revenueGrwthList){
                    if(rg.Product_Category__c !=null ){
                        String str = rg.Product_Category__c;
                        recordMap.put(str.toUpperCase(),rg);
                    }
                }
            } else if(objectName == 'Customer_Trade__c'){
                List<Customer_Trade__c> custTradeList = new List<Customer_Trade__c>();
                if(newDeal){
                    custTradeList = CustomerTradeCreationControllerLWC.getLists(dealId,'New');
                } else {                    
                    custTradeList = CustomerTradeCreationControllerLWC.getLists(dealId,'Existing');
                }
                
                for(Customer_Trade__c ct : custTradeList){
                    if(ct.Product_Category__c !=null ){
                        String str = ct.Product_Category__c;
                        recordMap.put(str.toUpperCase(),ct);
                    }
                }
            }
        } else {            
            throw new AuraHandledException('ObjectName cannot be null');
        }
        return recordMap;
    }
    
    @InvocableMethod(label='calculate DetailPnL' description='calculate DetailPnL' category='Detail P&L Projections')
    public static void calculateRecords(List<String> proformaId){
       // try{
            Map<String,Id> dealMap = new Map<String,Id>();
            profmId = proformaId[0];
            for(Deal__c dealRec : [Select id, RecordType.name,Proforma__r.Deal_Type__c, Proforma__r.Deal_Term__c, 
                                   Proforma__r.New_Or_Existing_Customer__c, Proforma__r.Route_to_Market__c
                                   From Deal__c Where proforma__c in :proformaId]){
                                       dealTerm = Integer.valueOf(dealRec.Proforma__r.Deal_Term__c);
                                       dealType = dealRec.Proforma__r.Deal_Type__c;
                                       routeMarket = dealRec.Proforma__r.Route_to_Market__c;
                                       if(dealRec.Proforma__r.New_Or_Existing_Customer__c == 'New'){
                                           isNew = true;
                                       } else {
                                           isNew = false;
                                       }
                                       dealMap.put(dealRec.RecordType.name, dealRec.Id);
                                   }
            
            if(!dealMap.isEmpty()){
                //New Deal Revenue Growth
                newDealRevGrwthCofMap = getRecords('Revenue_Growth__c',dealMap.get('New Deal'),true,true); 
                system.debug('newDealRevGrwthCofMap-'+newDealRevGrwthCofMap);
                newDealRevGrwthNonCofMap = getRecords('Revenue_Growth__c',dealMap.get('New Deal'),true,false);
                system.debug('newDealRevGrwthNonCofMap-'+newDealRevGrwthNonCofMap);
                
                //New Deal Customer Trade        
                newDealcustTradeMap = getRecords('Customer_Trade__c',dealMap.get('New Deal'),true,true);  
                system.debug('newDealcustTradeMap-'+newDealcustTradeMap);
                //Existing Deal Revenue Growth
                exDealRevGrwthCofMap = getRecords('Revenue_Growth__c',dealMap.get('Existing Deal'),false,true);
                system.debug('exDealRevGrwthCofMap-'+exDealRevGrwthCofMap);
                exDealRevGrwthNonCofMap = getRecords('Revenue_Growth__c',dealMap.get('Existing Deal'),false,false);
                system.debug('exDealRevGrwthNonCofMap-'+exDealRevGrwthNonCofMap);
                //Existing Customer Trade 
                exDealcustTradeMap = getRecords('Customer_Trade__c',dealMap.get('Existing Deal'),false,true);
                system.debug('exDealcustTradeMap-'+exDealcustTradeMap);
                
                
                for(Proforma_Product_Type__mdt pd : [Select MasterLabel, Product_Mix__c From Proforma_Product_Type__mdt
                                                     Where Active__c = true and product_Mix__c != null]){
                                                         productMap.put(pd.MasterLabel.toUpperCase(),pd.Product_Mix__c);
                                                     }
                
                if(!productMap.isEmpty() && !newDealRevGrwthCofMap.isEmpty() && !newDealRevGrwthNonCofMap.isEmpty()){
                    calculateCoffeePounds(false);
                    calculateProductSaleRevenue();
                    calculateCustomerDiscounts(false);
                    calculateDistFeesRate(false);
                    calculateMarginalContribution();
                    calculateMarketingAandP();
                    calculateTradeAssetExp(dealMap);
                    calculateCustomerCont();
                    calculateFixedDistributn();
                    calculateGlobe();
                    calculateOtherFixed();
                    calculateOP1();
                }
                    system.debug('All done');
                if(!recordToProcessMap.isEmpty()){  
                    List<Detail_P_L_Projection__c> recordToDelete = [Select id From Detail_P_L_Projection__c 
                                                                     Where Proforma__c in :proformaId];
                    if(!recordToDelete.isEmpty()){
                        delete recordToDelete;
                    }
                    insert recordToProcessMap.values();
                }
            }
        /*} catch(Exception e){
            system.debug('error'+e.getMessage());
            throw new AuraHandledException('Something went wrong. Contact System Administrator :'+e.getMessage());   
        }*/
    }
    
    public static Map<String,Decimal> calculateExistingAnnualRevenue(String name, String calType){
        Map<String,Decimal> nameVsDecimal = new Map<String,Decimal>();
        Revenue_Growth__c instance;
        if(productMap.containsKey(name) && productMap.get(name) == 'Coffee' && calType == 'Pounds'){
            for(String rec : exDealRevGrwthCofMap.keySet()){
                if(rec == name){
                    instance = (Revenue_Growth__c) exDealRevGrwthCofMap.get(name);
                    nameVsDecimal.put(name +' Core',(Decimal)ProformaDetailPNLFormulaFactory.calculateCoreCoffeePounds(false,instance));                    
                    nameVsDecimal.put(name +' Specialty',(Decimal)ProformaDetailPNLFormulaFactory.calculateSpecialtyCoffeePounds(false,instance));
                    if(dealType == 'Foodservice' && name == 'SBUX'){                    
                        nameVsDecimal.put(name +' Limited',(Decimal)ProformaDetailPNLFormulaFactory.calculateLimitedCoffeePounds(false,instance));
                    } else {
						nameVsDecimal.put(name +' Limited',0.00);                        
                    }
                    nameVsDecimal.put(name +' Coffee '+calType,instance!=null?(instance.Annual_LBS__c):0.0);
                }
            }
        }
        return nameVsDecimal;
    }
    
    public static  Map<String,Decimal> calculateNewDealYear1(String name, String calType){
        Map<String,Decimal> nameVsDecimal = new Map<String,Decimal>();
        Revenue_Growth__c instance;
        if(productMap.containsKey(name) && productMap.get(name) == 'Coffee' && calType == 'Pounds'){
            for(String rec : newDealRevGrwthCofMap.keySet()){
                if(rec == name){
                    instance = (Revenue_Growth__c) newDealRevGrwthCofMap.get(name);
                    nameVsDecimal.put(name +' Core',(Decimal)ProformaDetailPNLFormulaFactory.calculateCoreCoffeePounds(true,instance));                    
                    nameVsDecimal.put(name +' Specialty',(Decimal)ProformaDetailPNLFormulaFactory.calculateSpecialtyCoffeePounds(true,instance));                    
                    if(dealType == 'Foodservice' && name == 'SBUX'){   
                        nameVsDecimal.put(name +' Limited',(Decimal)ProformaDetailPNLFormulaFactory.calculateLimitedCoffeePounds(true,instance)); 
                    } else {
						nameVsDecimal.put(name +' Limited',0.00);                        
                    }
                    nameVsDecimal.put(name +' Coffee '+calType,instance!=null?(instance.Yr_1__c):0.0);
                }
            }
        }
        return nameVsDecimal;
    }
    
    public static void calculateNewDealRemainingYears(){
        Map<String,Decimal> remainingYearCoffee;
        for(String str: productMap.keySet()){
            String name = str + ' Coffee Pounds';
            if(recordToProcessMap.containsKey(name)){
                remainingYearCoffee = new Map<String,Decimal>();
        		remainingYearCoffee = ProformaDetailPNLFormulaFactory.calculateTotalCoffeePounds2to5Years((Revenue_Growth__c) newDealRevGrwthCofMap.get(str));
                recordToProcessMap.get(name).Sub_Type__c = null;
                recordToProcessMap.get(name).type__c = null;
                recordToProcessMap.get(name).New_Deal_Year_2__c = dealTerm >= 2?remainingYearCoffee.get('Yr2'):0;
                recordToProcessMap.get(name).New_Deal_Year_3__c = dealTerm >= 3?remainingYearCoffee.get('Yr3'):0;
                recordToProcessMap.get(name).New_Deal_Year_4__c = dealTerm == 5?remainingYearCoffee.get('Yr4'):0;
                recordToProcessMap.get(name).New_Deal_Year_5__c = dealTerm == 5?remainingYearCoffee.get('Yr5'):0;
            }
        }
    }
    
    public static  void calculateCoffeePounds(Boolean isTotalNeeded){
        Detail_P_L_Projection__c recordInstance;
        Map<String,Decimal> mixVsPoundsExist;
        Map<String,Decimal> mixVsPoundsNew;
        for(String pd : productMap.keySet()){
            if(productMap.get(pd) == 'Coffee'){
                if(!isNew){                    
                    mixVsPoundsExist = calculateExistingAnnualRevenue(pd,'Pounds');
                    for(String exStr : mixVsPoundsExist.keySet()){
                        recordInstance = ProformaDetailPNLFormulaFactory.initializeDetailRecord(exStr,pd+' Coffee',profmId);
                        recordInstance.Rolling_12_Annual__c = mixVsPoundsExist.get(exStr);
                        recordToProcessMap.put(exStr,recordInstance);
                    }
                }
                mixVsPoundsNew = new Map<String,Decimal>();
                mixVsPoundsNew = calculateNewDealYear1(pd,'Pounds');
                for(String exStr : mixVsPoundsNew.keySet()){
                    if(recordToProcessMap.containsKey(exStr)){
                        recordInstance = recordToProcessMap.get(exStr);                        
                        recordInstance.New_Deal_Year_1__c = mixVsPoundsNew.get(exStr);
                    } else {
                        recordInstance = ProformaDetailPNLFormulaFactory.initializeDetailRecord(exStr,pd+' Coffee',profmId);
                        recordInstance.New_Deal_Year_1__c = mixVsPoundsNew.get(exStr);
                        recordToProcessMap.put(exStr,recordInstance);
                    }
                }
            }
        }
        calculateNewDealRemainingYears();        
        calculateCoffeeMixRemainingYears();
        Detail_P_L_Projection__c totalCoffee = ProformaDetailPNLFormulaFactory.initializeDetailRecord('Total Coffee Pounds',null,profmId);
        Detail_P_L_Projection__c subxCoffee = recordToProcessMap.get('SBUX Coffee Pounds');
        Detail_P_L_Projection__c sbcCoffee = recordToProcessMap.get('SBC Coffee Pounds');
        for(Detail_P_L_Projection__c rec: recordToProcessMap.values()){
            if(rec.Type__c != null && rec.Type__c.equalsIgnoreCase('Total Coffee Pounds')){
                totalCoffee.Rolling_12_Annual__c = totalCoffee.Rolling_12_Annual__c + (rec.Rolling_12_Annual__c!= null? rec.Rolling_12_Annual__c:0);
                totalCoffee.New_Deal_Year_1__c = totalCoffee.New_Deal_Year_1__c + (rec.New_Deal_Year_1__c!=null? rec.New_Deal_Year_1__c:0);
                totalCoffee.New_Deal_Year_2__c = totalCoffee.New_Deal_Year_2__c + (rec.New_Deal_Year_2__c!=null? rec.New_Deal_Year_2__c:0);
                totalCoffee.New_Deal_Year_3__c = totalCoffee.New_Deal_Year_3__c + (rec.New_Deal_Year_3__c!=null? rec.New_Deal_Year_3__c:0);
                totalCoffee.New_Deal_Year_4__c = totalCoffee.New_Deal_Year_4__c + (rec.New_Deal_Year_4__c!=null? rec.New_Deal_Year_4__c:0);
                totalCoffee.New_Deal_Year_5__c = totalCoffee.New_Deal_Year_5__c + (rec.New_Deal_Year_5__c!=null? rec.New_Deal_Year_5__c:0);
            }
        }
        recordToProcessMap.put('Total Coffee Pounds',totalCoffee);
            
    }
    
    public static void calculateCoffeeMixRemainingYears(){
        Revenue_Growth__c rec;
        for(String str: recordToProcessMap.keySet()){
            String brand = str.split(' ')[0];
            rec = new Revenue_Growth__c();
            rec = (Revenue_Growth__c) newDealRevGrwthCofMap.get(brand);
            if(str.contains('Core')){
            	ProformaDetailPNLFormulaFactory.calculateMixCoffeePounds(dealTerm,recordToProcessMap.get(str),recordToProcessMap.get(brand+' Coffee Pounds'), rec.Core__c);
            } else if(str.contains('Specialty')) {                
            	ProformaDetailPNLFormulaFactory.calculateMixCoffeePounds(dealTerm,recordToProcessMap.get(str),recordToProcessMap.get(brand+' Coffee Pounds'), rec.Specialty__c);
            } else if(str.contains('Limited')) {
                ProformaDetailPNLFormulaFactory.calculateMixCoffeePounds(dealTerm,recordToProcessMap.get(str),recordToProcessMap.get(brand+' Coffee Pounds'), rec.Limited__c);
            }
        }
    }
    
    public static void calculateProductSaleRevenue(){
        Detail_P_L_Projection__c recordInstance;
        Revenue_Growth__c instance;
        for(String pd : productMap.keySet()){
            instance = new Revenue_Growth__c();
            recordInstance = ProformaDetailPNLFormulaFactory.initializeDetailRecord(pd,'Sales',profmId);
            if(productMap.get(pd) == 'Coffee'){
                if(!isNew){                    
            		instance = (Revenue_Growth__c) exDealRevGrwthCofMap.get(pd);
                	recordInstance.Rolling_12_Annual__c = ProformaDetailPNLFormulaFactory.calculateCofMixYear1Sales(false, instance);
                }
                instance = (Revenue_Growth__c) newDealRevGrwthCofMap.get(pd);
                
                recordInstance.New_Deal_Year_1__c = ProformaDetailPNLFormulaFactory.calculateCofMixYear1Sales(true, instance);
                
                if(dealTerm > 1){
                    Detail_P_L_Projection__c coffeePoundRec = recordToProcessMap.get(pd+' Coffee Pounds');

                    if(dealTerm >=2){
                        recordInstance.New_Deal_Year_2__c =
                            ProformaDetailPNLFormulaFactory.calculateCofMix2to5Year(coffeePoundRec.New_Deal_Year_2__c,instance);
                    }
                    if(dealTerm >=3){
                        recordInstance.New_Deal_Year_3__c = 
                            ProformaDetailPNLFormulaFactory.calculateCofMix2to5Year(coffeePoundRec.New_Deal_Year_3__c,instance);
                    }
                    if(dealTerm ==5){
                        recordInstance.New_Deal_Year_4__c = 
                            ProformaDetailPNLFormulaFactory.calculateCofMix2to5Year(coffeePoundRec.New_Deal_Year_4__c,instance);
                        recordInstance.New_Deal_Year_5__c = 
                            ProformaDetailPNLFormulaFactory.calculateCofMix2to5Year(coffeePoundRec.New_Deal_Year_5__c,instance);
                    }
                }
            } else {
                if(!isNew){                    
            		instance = (Revenue_Growth__c) exDealRevGrwthNonCofMap.get(pd);
                	recordInstance.Rolling_12_Annual__c = ProformaDetailPNLFormulaFactory.calculateNonCofMixYear1Sales(false, instance);
                }
                instance = (Revenue_Growth__c) newDealRevGrwthNonCofMap.get(pd);
                recordInstance.New_Deal_Year_1__c = ProformaDetailPNLFormulaFactory.calculateNonCofMixYear1Sales(true, instance);
                
                //Added as a part of NCPSL-20870 to skip the below if conditions of Year2,Year3,Year4,Year5 added the below if condition 
                if(pd != 'Equipment'){
                   
                    if(dealTerm >=2){
                        recordInstance.New_Deal_Year_2__c = 
                            ProformaDetailPNLFormulaFactory.calculateNonCofMixYear2to5Year(recordInstance.New_Deal_Year_1__c,2,instance);
                    }
                    if(dealTerm >=3){
                        recordInstance.New_Deal_Year_3__c = 
                            ProformaDetailPNLFormulaFactory.calculateNonCofMixYear2to5Year(recordInstance.New_Deal_Year_2__c,3,instance);
                    }
                    if(dealTerm ==5){
                        recordInstance.New_Deal_Year_4__c = 
                            ProformaDetailPNLFormulaFactory.calculateNonCofMixYear2to5Year(recordInstance.New_Deal_Year_3__c,4,instance);
                        recordInstance.New_Deal_Year_5__c = 
                            ProformaDetailPNLFormulaFactory.calculateNonCofMixYear2to5Year(recordInstance.New_Deal_Year_4__c,5,instance);
                    }
                }
            }
            recordToProcessMap.put(pd,recordInstance);
            productVsSalesMap.put(pd,recordInstance);
        }
        productVsSalesMap.put('Net Proceeds of Sales',calculateNetProceedSales('Net Proceeds of Sales',false,productVsSalesMap));
        recordToProcessMap.put('Net Proceeds of Sales',productVsSalesMap.get('Net Proceeds of Sales'));
        recordToProcessMap.put('NPS Excl Equipment',calculateNetProceedSales('NPS Excl Equipment',true,productVsSalesMap));
        recordToProcessMap.put('Non-Coffee NPS',calculateNetProceedSales('Non-Coffee NPS',true,productVsSalesMap));
    }
    
    public static Detail_P_L_Projection__c calculateNetProceedSales(String typeName,Boolean isTypePresent, Map<String,Detail_P_L_Projection__c> productVsSalesMap){
		Detail_P_L_Projection__c calculatedTotal = new Detail_P_L_Projection__c();
        calculatedTotal.Name = typeName;
        if(isTypePresent){
            calculatedTotal.type__c = typeName;
        }
        calculatedTotal.proforma__c = profmId;
        calculatedTotal.Rolling_12_Annual__c = 0;
        calculatedTotal.New_Deal_Year_1__c = 0;
        calculatedTotal.New_Deal_Year_2__c = 0;
        calculatedTotal.New_Deal_Year_3__c = 0;
        calculatedTotal.New_Deal_Year_4__c = 0;
        calculatedTotal.New_Deal_Year_5__c = 0;
        
        if(typeName.contains('Net Proceeds')){ 
            for(Detail_P_L_Projection__c detail: productVsSalesMap.values()){
            	calculatedTotal.Rolling_12_Annual__c = calculatedTotal.Rolling_12_Annual__c + detail.Rolling_12_Annual__c;

                calculatedTotal.New_Deal_Year_1__c = calculatedTotal.New_Deal_Year_1__c + detail.New_Deal_Year_1__c;

                calculatedTotal.New_Deal_Year_2__c = calculatedTotal.New_Deal_Year_2__c + detail.New_Deal_Year_2__c;

                calculatedTotal.New_Deal_Year_3__c = calculatedTotal.New_Deal_Year_3__c + detail.New_Deal_Year_3__c;

                calculatedTotal.New_Deal_Year_4__c = calculatedTotal.New_Deal_Year_4__c + detail.New_Deal_Year_4__c;

                calculatedTotal.New_Deal_Year_5__c = calculatedTotal.New_Deal_Year_5__c + detail.New_Deal_Year_5__c;
            }
        } else if(typeName.contains('Equipment')){
            	Detail_P_L_Projection__c netproceeds = productVsSalesMap.get('Net Proceeds of Sales');
            	Detail_P_L_Projection__c equipment = productVsSalesMap.get('EQUIPMENT');
            	calculatedTotal.Rolling_12_Annual__c = (netproceeds.Rolling_12_Annual__c != null? netproceeds.Rolling_12_Annual__c:0) - 
                    (equipment.Rolling_12_Annual__c != null? equipment.Rolling_12_Annual__c:0);
                calculatedTotal.New_Deal_Year_1__c = (netproceeds.New_Deal_Year_1__c != null? netproceeds.New_Deal_Year_1__c:0) 
                    - (equipment.New_Deal_Year_1__c != null? equipment.New_Deal_Year_1__c:0);
                calculatedTotal.New_Deal_Year_2__c = (netproceeds.New_Deal_Year_2__c  != null? netproceeds.New_Deal_Year_2__c:0)
                    - (equipment.New_Deal_Year_2__c != null? equipment.New_Deal_Year_2__c:0);
                calculatedTotal.New_Deal_Year_3__c = (netproceeds.New_Deal_Year_3__c != null? netproceeds.New_Deal_Year_3__c:0)
                    - (equipment.New_Deal_Year_3__c != null? equipment.New_Deal_Year_3__c:0);
                calculatedTotal.New_Deal_Year_4__c = (netproceeds.New_Deal_Year_4__c != null? netproceeds.New_Deal_Year_4__c:0)
                    - (equipment.New_Deal_Year_4__c != null? equipment.New_Deal_Year_4__c:0);
                calculatedTotal.New_Deal_Year_5__c = netproceeds.New_Deal_Year_5__c != null? netproceeds.New_Deal_Year_5__c:0
                    - (equipment.New_Deal_Year_5__c != null? equipment.New_Deal_Year_5__c:0);
        } else if(typeName.contains('Non-Coffee')){
           		Detail_P_L_Projection__c netproceeds = productVsSalesMap.get('Net Proceeds of Sales');
            	Detail_P_L_Projection__c equipment = productVsSalesMap.get('EQUIPMENT');
           		Detail_P_L_Projection__c sbux = productVsSalesMap.get('SBUX');
            	Detail_P_L_Projection__c sbc = productVsSalesMap.get('SBC');
            	calculatedTotal.Rolling_12_Annual__c = (netproceeds.Rolling_12_Annual__c - sbux.Rolling_12_Annual__c 
                    									- sbc.Rolling_12_Annual__c - equipment.Rolling_12_Annual__c);
                calculatedTotal.New_Deal_Year_1__c = (netproceeds.New_Deal_Year_1__c - sbux.New_Deal_Year_1__c 
                    									- sbc.New_Deal_Year_1__c - equipment.New_Deal_Year_1__c);
                calculatedTotal.New_Deal_Year_2__c = (netproceeds.New_Deal_Year_2__c - sbux.New_Deal_Year_2__c 
                    									- sbc.New_Deal_Year_2__c - equipment.New_Deal_Year_2__c);
                calculatedTotal.New_Deal_Year_3__c = (netproceeds.New_Deal_Year_3__c - sbux.Rolling_12_Annual__c 
                    									- sbc.New_Deal_Year_3__c - equipment.New_Deal_Year_3__c);
                calculatedTotal.New_Deal_Year_4__c = (netproceeds.New_Deal_Year_4__c - sbux.New_Deal_Year_4__c 
                    									- sbc.New_Deal_Year_4__c - equipment.New_Deal_Year_4__c);
                calculatedTotal.New_Deal_Year_5__c = (netproceeds.New_Deal_Year_5__c - sbux.New_Deal_Year_5__c 
                    									- sbc.New_Deal_Year_5__c - equipment.New_Deal_Year_5__c);
        }
        //system.debug(calculatedTotal.name+'-- '+calculatedTotal);
        return calculatedTotal;
    }
    
    public static void calculateCustomerDiscounts(Boolean isTotalNeeded){
        Customer_Trade__c exRecSBUX = (Customer_Trade__c)exDealcustTradeMap.get('SBUX');
        Customer_Trade__c newRecSBUX = (Customer_Trade__c)newDealcustTradeMap.get('SBUX');
        Customer_Trade__c exRecSBC = (Customer_Trade__c)exDealcustTradeMap.get('SBC');
        Customer_Trade__c newRecSBC = (Customer_Trade__c)newDealcustTradeMap.get('SBC');
        recordToProcessMap.put('SBUX % Off Discount',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('SBUX % Off Discount',profmId,
                                                                                     recordToProcessMap.get('SBUX'), 
                                                                                     (exRecSBUX != null?exRecSBUX.Proposed_Discount_Off_List__c/100:0),
                                                                                     (newRecSBUX.Proposed_Discount_Off_List__c/100)));
        recordToProcessMap.put('SBUX Coffee Volume Rebates',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('SBUX Coffee Volume Rebates',profmId,
                                                                                     recordToProcessMap.get('SBUX Coffee Pounds'),
                                                                                     (exRecSBUX != null?exRecSBUX.Coffee_Volume_Rebate_R_G_Lb__c:0),
                                                                                     (newRecSBUX.Coffee_Volume_Rebate_R_G_Lb__c)));
        recordToProcessMap.put('SBC % Off Discount',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('SBC % Off Discount',profmId,
                                                                                     recordToProcessMap.get('SBC'),
                                                                                     (exRecSBUX != null?exRecSBC.Proposed_Discount_Off_List__c/100:0),
                                                                                     (newRecSBC.Proposed_Discount_Off_List__c/100)));
        recordToProcessMap.put('SBC Coffee Volume Rebates',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('SBC Coffee Volume Rebates',profmId,
                                                                                     recordToProcessMap.get('SBC Coffee Pounds'),
                                                                                     (exRecSBUX != null?exRecSBC.Coffee_Volume_Rebate_R_G_Lb__c:0),
                                                                                     (newRecSBC.Coffee_Volume_Rebate_R_G_Lb__c)));
        recordToProcessMap.put('Tea Discount',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('Tea Discount',profmId,
                                                                                     recordToProcessMap.get('TEAVANA'),
                                                                                     (exRecSBUX != null?exRecSBUX.Teavana_Rebate_of_NPS__c/100:0),
                                                                                     (newRecSBUX.Teavana_Rebate_of_NPS__c/100)));
        recordToProcessMap.put('Non-Coffee Rebates',
                               ProformaDetailPNLFormulaFactory.calculateNonCoffeeRebateDiscount('Non-Coffee Rebates',profmId,
                                                                                     recordToProcessMap.get('TEAVANA'),recordToProcessMap.get('Non-Coffee NPS'),
                                                                                     (exRecSBUX != null?exRecSBUX.Non_Coffee_Rebate_of_NPS__c/100:0),
                                                                                     (newRecSBUX.Non_Coffee_Rebate_of_NPS__c/100)));
        recordToProcessMap.put('Contract Marketing % of NPS',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('Contract Marketing % of NPS',profmId,
                                                                                     recordToProcessMap.get('NPS Excl Equipment'),
                                                                                     (exRecSBUX != null?exRecSBUX.Contract_Marketing_Support_of_NPS__c/100:0),
                                                                                     (newRecSBUX.Contract_Marketing_Support_of_NPS__c/100)));
        recordToProcessMap.put('Contract Marketing $ per R&G Lb',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('Contract Marketing $ per R&G Lb',profmId,
                                                                                     recordToProcessMap.get('Total Coffee Pounds'),
                                                                                     (exRecSBUX != null?exRecSBUX.Contract_Marketing_Support_R_G_Lb__c:0),
                                                                                     (newRecSBUX.Contract_Marketing_Support_R_G_Lb__c)));
        recordToProcessMap.put('Contract Marketing Support (Lump Sum)',
                               ProformaDetailPNLFormulaFactory.calculateLumpSumDiscount('Contract Marketing Support (Lump Sum)',profmId,
                                                                                     (exRecSBUX != null?exRecSBUX.Contract_Marketing_Annual_Cost__c/100:0),
                                                                                     (newRecSBUX.Contract_Marketing_Year_1__c/100),                                                                                       
                                                                                     (newRecSBUX.Contract_Marketing_Ongoing_Annual__c/100)));
        recordToProcessMap.put('Equipment Allowance $ per R&G Lb',
                               ProformaDetailPNLFormulaFactory.calculateMiscDiscount('Equipment Allowance $ per R&G Lb',profmId,
                                                                                     recordToProcessMap.get('Total Coffee Pounds'),
                                                                                     (exRecSBUX != null?exRecSBUX.Equipment_Allowance_R_G_Lb__c:0),
                                                                                     (newRecSBUX.Equipment_Allowance_R_G_Lb__c)));

        recordToProcessMap.put('Equipment Allowance (Lump Sum)',
                               ProformaDetailPNLFormulaFactory.calculateLumpSumDiscount('Equipment Allowance (Lump Sum)',profmId,
                                                                                     (exRecSBUX != null?exRecSBUX.Equipment_Allowance_Annual_Cost__c/100:0),
                                                                                     (newRecSBUX.Equipment_Allowance_Year_1__c/100), 
                                                                                      (newRecSBUX.Equipment_Allowance_Ongoing_Annual__c/100)));
        recordToProcessMap.put('Tiered Rebate',ProformaDetailPNLFormulaFactory.initializeDetailRecord('Tiered Rebate','Discount',profmId));
        recordToProcessMap.put('Growth Rebate',ProformaDetailPNLFormulaFactory.initializeDetailRecord('Growth Rebate','Discount',profmId));
        recordToProcessMap.put('Customer Discount',ProformaDetailPNLFormulaFactory.calculateTotalCustomerDiscount('Customer Discount',profmId));  
        recordToProcessMap.put('Customer Discount % of NPS',ProformaDetailPNLFormulaFactory.calculateCustomerDiscountNPS('Customer Discount % of NPS',profmId,
                                                                                                                           recordToProcessMap.get('Customer Discount'),
                                                                                                                          productVsSalesMap.get('Net Proceeds of Sales')));        
    }
    
    public static void calculateDistFeesRate(Boolean isTotalNeeded){
       Map<String,decimal> productVsConstantFS = new Map<String,decimal>();
       Map<String,decimal> productVsConstantOCS = new Map<String,decimal>();
       Map<String,decimal> productVsCogsRate = new Map<String,decimal>();
       Decimal earlyPaymentDiscount=0;
       Decimal varibleExpenceCogs=0;
        for(Finance_Constants__c fcrec:[Select id,name,Description__c,Dist_Fees_FS_Allowance__c,Variable_Expense__c,Fixed_Expense__c
                                        ,Year_Total_Division_Forecast_OF__c from Finance_Constants__c]){
            if(fcrec.name.contains('FS')){
                productVsConstantFS.put(fcrec.name.toUpperCase(),fcrec.Dist_Fees_FS_Allowance__c);                
            } else if(fcrec.name.contains('OCS')){
                productVsConstantOCS.put(fcrec.name.toUpperCase(),fcrec.Dist_Fees_FS_Allowance__c);
                if(!productVsCogsRate.containsKey(fcrec.name.split(' ')[0])){
                    String str = fcrec.name.split(' ')[0];
                    productVsCogsRate.put(str.toUpperCase(),fcrec.Variable_Expense__c);
                }
            } else if(fcrec.name.equalsIgnoreCase('EARLY PAYMENT TERMS DISCOUNTS')){
                earlyPaymentDiscount = fcrec.Dist_Fees_FS_Allowance__c;
            } else if(fcrec.name.equalsIgnoreCase('Variable Distribution Expense')){
                varibleExpenceCogs = fcrec.Variable_Expense__c;
            } else if(fcrec.Description__c == 'FIXED EXPENSES'){
                productVsFixedExp.put(fcrec.name.toUpperCase(), fcrec.Fixed_Expense__c);
            } else if(fcrec.Description__c == 'VARIABLE EXPENSES'){
                productVsCogsRate.put(fcrec.name.toUpperCase(),fcrec.Variable_Expense__c);               
            } else if(fcrec.Description__c.equalsIgnoreCase('Year Total')){
                yearToDivisions.put(fcrec.name,fcrec.Year_Total_Division_Forecast_OF__c);              
            }
            
        }
        if(!yearToDivisions.isEmpty() && yearToDivisions.get('Net Proceeds of Sales') != null){  
            recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Apr_DF__c = yearToDivisions.get('Net Proceeds of Sales');
            recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Impact__c = ((recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Apr_DF__c - 
                                                                                   recordToProcessMap.get('Net Proceeds of Sales').Rolling_12_Annual__c)
            + recordToProcessMap.get('Net Proceeds of Sales').New_Deal_Year_1__c);
        } else {           
        	recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Apr_DF__c = 0;   
            recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Impact__c = 0;
        }
        
        
        calculateDistFeesFSRate(productVsConstantFS);
        calculateDistFeesOCSRate(productVsConstantOCS);
        recordToProcessMap.put('Early Payment Terms Discounts',
                               ProformaDetailPNLFormulaFactory.calculateDistFees('Early Payment Terms Discounts',null,profmId,earlyPaymentDiscount,
                                                                                     (productVsSalesMap.get('Net Proceeds of Sales'))));
        recordToProcessMap.put('Total Allowances (Trade, Dist Fees, Cash Disc)',
                               ProformaDetailPNLFormulaFactory.calculateTotalAllowances('Total Allowances (Trade, Dist Fees, Cash Disc)',
                                                                                        profmId,recordToProcessMap.get('Customer Discount')));
        recordToProcessMap.put('Total Allowances % of NPS',
                               ProformaDetailPNLFormulaFactory.calculateTotalAllowanceNPS('Total Allowances % of NPS',
                                                                                        profmId,recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)'),
                                                                                       productVsSalesMap.get('Net Proceeds of Sales')));
        calculateNNSTotal();
        recordToProcessMap.put('Variable Distribution Expense',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Variable Distribution Expense',null,profmId,varibleExpenceCogs,
                                                                                        productVsSalesMap.get('Net Proceeds of Sales')));
        calculateNNSNotApplicableToRoyality();        
        calculateCOGSRate(productVsCogsRate);
    }
    
    public static void calculateDistFeesFSRate(Map<String,decimal> productVsConstantFS){
        String name = 'Dist Fees FS';
        recordToProcessMap.put(name+' Coffee (SBUX)',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Coffee (SBUX)',name,profmId,
                                                                                     (productVsConstantFS.get('SBUX FS')),
                                                                                     (recordToProcessMap.get('SBUX Coffee Pounds'))));
        recordToProcessMap.put(name+' Coffee (SBC)',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Coffee (SBC)',name,profmId,
                                                                                     (productVsConstantFS.get('SBC FS')),
                                                                                     (recordToProcessMap.get('SBC Coffee Pounds'))));
        recordToProcessMap.put(name+' Paper',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Paper',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+ ' PAPER')),
                                                                                     (recordToProcessMap.get('PAPER'))));
        recordToProcessMap.put(name+' Teavana',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Teavana',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+' TEAVANA')),
                                                                                     (recordToProcessMap.get('TEAVANA'))));
        recordToProcessMap.put(name+' Beverage',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Beverage',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+' BEVERAGE')),
                                                                                     (recordToProcessMap.get('BEVERAGE'))));
        system.debug('productVsConstantFS'+productVsConstantFS);
        recordToProcessMap.put(name+' SBUX KCUP',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBUX KCUP',name,profmId,
                                                                                     (productVsConstantFS.get('DIST FEES FS KCUP')),
                                                                                     (recordToProcessMap.get('SBUX KCUP'))));
        recordToProcessMap.put(name+' SBC KCUP',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBC KCUP',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+' KCUP')),
                                                                                     (recordToProcessMap.get('SBC KCUP'))));
        recordToProcessMap.put(name+' SBUX Cold Brew',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBUX Cold Brew',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+' SBUX COLD BREW')),
                                                                                     (recordToProcessMap.get('SBUX COLD BREW'))));
        recordToProcessMap.put(name+' Other',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Other',name,profmId,
                                                                                     (productVsConstantFS.get(name.toUpperCase()+' OTHER')),
                                                                                     (recordToProcessMap.get('OTHER'))));
    }
    
    public static void calculateDistFeesOCSRate(Map<String,decimal> productVsConstantOCS){
        String name = 'Dist Fees OCS';
        recordToProcessMap.put(name+' Coffee (SBUX)',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Coffee (SBUX)',name,profmId,
                                                                                     (productVsConstantOCS.get('SBUX OCS')),
                                                                                     (recordToProcessMap.get('SBUX Coffee Pounds'))));
        recordToProcessMap.put(name+' Coffee (SBC)',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Coffee (SBC)',name,profmId,
                                                                                     (productVsConstantOCS.get('SBC OCS')),
                                                                                     (recordToProcessMap.get('SBC Coffee Pounds'))));
        recordToProcessMap.put(name+' Paper',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Paper',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' PAPER')),
                                                                                     (recordToProcessMap.get('PAPER'))));
        recordToProcessMap.put(name+' Teavana',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Teavana',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' TEAVANA')),
                                                                                     (recordToProcessMap.get('TEAVANA'))));
        recordToProcessMap.put(name+' Beverage',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Beverage',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' BEVERAGE')),
                                                                                     (recordToProcessMap.get('BEVERAGE'))));
        recordToProcessMap.put(name+' SBUX KCUP',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBUX KCUP',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' KCUP')),
                                                                                     (recordToProcessMap.get('SBUX KCUP'))));
        recordToProcessMap.put(name+' SBC KCUP',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBC KCUP',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' KCUP')),
                                                                                     (recordToProcessMap.get('SBC KCUP'))));
        recordToProcessMap.put(name+' SBUX Cold Brew',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' SBUX Cold Brew',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' SBUX COLD BREW')),
                                                                                     (recordToProcessMap.get('SBUX COLD BREW'))));
        recordToProcessMap.put(name+' Other',
                               ProformaDetailPNLFormulaFactory.calculateDistFees(name+' Other',name,profmId,
                                                                                     (productVsConstantOCS.get(name.toUpperCase()+' OTHER')),
                                                                                     (recordToProcessMap.get('OTHER'))));
    
    }
    
    public static void calculateNNSTotal(){
        recordToProcessMap.put('Net Net Sales Total',
                               ProformaDetailPNLFormulaFactory.calculateNNSTotal('Net Net Sales Total',
                                                                                        profmId,recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)'),
                                                                                        productVsSalesMap.get('Net Proceeds of Sales')));
    }
    
    public static void calculateNNSNotApplicableToRoyality(){
        Customer_Trade__c newCustRecd = (Customer_Trade__c)newDealcustTradeMap.get('SBUX');
        recordToProcessMap.put('NNS not applicable to Royalty calculation',
                               ProformaDetailPNLFormulaFactory.calculateNNSNotApplicableToRoyality('NNS not applicable to Royalty calculation',
                                                                                        profmId,newCustRecd.Rebate_Measure__c, recordToProcessMap));
    }
    
    public static void calculateCOGSRate(Map<String,decimal> productVsCogsMap){
        String subtype = 'Product COGS';
        Revenue_Calculator__c rcRecord = [Select id,Yr_Revenue_SBUXColdBrew_Conc__c,Yr_Revenue_SBUXColdBrew_Pwdr__c,
                                          Est_1st_Yr_Revenue_SBUX_Cold_Brew_Co__c,Est_1st_Yr_Revenue_SBUX_Cold_Brew_Po__c
                                          from Revenue_Calculator__c Where proforma_Name__c = :profmId];
        Decimal exSbuxBrewConc = rcRecord.Yr_Revenue_SBUXColdBrew_Conc__c;
        Decimal exSbuxBrewPwdr =rcRecord.Yr_Revenue_SBUXColdBrew_Pwdr__c;
        Decimal newSbuxBrewConc = rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Co__c;
        Decimal newSbuxBrewPwdr = rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Po__c;
        recordToProcessMap.put('SBUX Coffee',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('SBUX Coffee',subtype,
                                                                                        profmId,productVsCogsMap.get('SBUX COFFEE'),
                                                                                        recordToProcessMap.get('SBUX')));
        recordToProcessMap.put('SBUX Cold Brew Conc',
                               ProformaDetailPNLFormulaFactory.calculateBrewVariableExpense('SBUX Cold Brew Conc',subtype,profmId, productVsCogsMap.get('SBUX COLD BREW CONC'),
                                                                                        newSbuxBrewConc,exSbuxBrewConc,(Revenue_Growth__c)newDealRevGrwthNonCofMap.get('SBUX COLD BREW')));
        recordToProcessMap.put('SBUX Cold Brew Powder',
                               ProformaDetailPNLFormulaFactory.calculateBrewVariableExpense('SBUX Cold Brew Powder',subtype,profmId,productVsCogsMap.get('SBUX COLD BREW POWDER'),
                                                                                        newSbuxBrewPwdr,exSbuxBrewPwdr,(Revenue_Growth__c)newDealRevGrwthNonCofMap.get('SBUX COLD BREW')));
        recordToProcessMap.put('SBC Coffee',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('SBC Coffee',subtype,
                                                                                        profmId,productVsCogsMap.get('SBC COFFEE'),
                                                                                        recordToProcessMap.get('SBC')));
        recordToProcessMap.put('Paper Packaging',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Paper Packaging',subtype,
                                                                                        profmId,productVsCogsMap.get('PAPER'),
                                                                                        recordToProcessMap.get('PAPER')));
        recordToProcessMap.put('Teavana',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Teavana',subtype,
                                                                                        profmId,productVsCogsMap.get('TEAVANA'),
                                                                                        recordToProcessMap.get('TEAVANA')));
        recordToProcessMap.put('Beverage',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Beverage',subtype,
                                                                                        profmId,productVsCogsMap.get('BEVERAGE'),
                                                                                        recordToProcessMap.get('BEVERAGE')));
        recordToProcessMap.put('SBUX KCup',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('SBUX KCUP',subtype,
                                                                                        profmId,productVsCogsMap.get('SBUX KCUP'),
                                                                                        recordToProcessMap.get('SBUX KCUP')));
        recordToProcessMap.put('SBC KCup',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('SBC KCUP',subtype,
                                                                                        profmId,productVsCogsMap.get('SBC KCUP'),
                                                                                        recordToProcessMap.get('SBC KCUP')));
        recordToProcessMap.put('Equipment (sold)',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Equipment (sold)',subtype,
                                                                                        profmId,productVsCogsMap.get('EQUIPMENT'),
                                                                                        recordToProcessMap.get('EQUIPMENT')));
        recordToProcessMap.put('Other Revenue',
                               ProformaDetailPNLFormulaFactory.calculateVariableExpense('Other Revenue',subtype,
                                                                                        profmId,productVsCogsMap.get('OTHER REVENUE'),
                                                                                        recordToProcessMap.get('OTHER')));
        recordToProcessMap.put('Total Product COGS',
                               ProformaDetailPNLFormulaFactory.calculateTotalCOGS('Total Product COGS',profmId));
        
        recordToProcessMap.put('Third Party Royalty (SBUX Royalty)',
                               ProformaDetailPNLFormulaFactory.calculateSBUXRoyality('Third Party Royalty (SBUX Royalty)',
                                                                                     profmId,productVsCogsMap.get('THIRD PARTY ROYALTY'),                                                                                     	
                                                                                        recordToProcessMap.get('Net Net Sales Total'),
                                                                                    	recordToProcessMap.get('NNS not applicable to Royalty calculation')));
    }
    
    public static void calculateMarginalContribution(){
        recordToProcessMap.put('Marginal Contribution',
                               ProformaDetailPNLFormulaFactory.calculateMarginalContribution('Marginal Contribution',
                                                                                        profmId, recordToProcessMap));
        recordToProcessMap.put('Marginal Contribution % NNS (40% Target)',
                               ProformaDetailPNLFormulaFactory.calculateMarginalContributionPercent('Marginal Contribution % NNS (40% Target)',
                                                                                            profmId, recordToProcessMap.get('Marginal Contribution'),
                                                                                            recordToProcessMap.get('Net Net Sales Total')));
    
    }
    
    public static void calculateMarketingAandP(){
        recordToProcessMap.put('PFME (Marketing A&P)',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('PFME (Marketing A&P)', profmId, 
                                                                                             productVsFixedExp.get('PFME (MARKETING A&P)'),
                                                                                             recordToProcessMap.get('Net Net Sales Total')));
        
    }
    
    public static void calculateTradeAssetExp(Map<String,Id> dealMap){
        recordToProcessMap.put('Trade Asset Expense (Freight)',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('Trade Asset Expense (Freight)',profmId, 
                                                                                                   productVsFixedExp.get('TRADE ASSET EXPENSE (FREIGHT)'),
                                                                                             recordToProcessMap.get('Net Net Sales Total')));
        recordToProcessMap.put('Trade Asset Expense (Depreciation) SBUX/SBC',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpenseDepre('Trade Asset Expense (Depreciation) SBUX/SBC',profmId,
                                                                                          dealTerm, dealMap));
        recordToProcessMap.put('Trade Asset Expense (R&M)',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('Trade Asset Expense (R&M)',profmId, 
                                                                                                   productVsFixedExp.get('TRADE ASSET EXPENSE (R&M)'),
                                                                                             recordToProcessMap.get('Net Net Sales Total')));
        recordToProcessMap.put('Trade Asset Expense Total',
                               ProformaDetailPNLFormulaFactory.calculateTotalFixedExpense('Trade Asset Expense Total',profmId,recordToProcessMap));
        
        recordToProcessMap.put('OPFE/BG',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('OPFE/BG',profmId, productVsFixedExp.get('OPFE/BG'),
                                                                                             recordToProcessMap.get('Net Net Sales Total')));    
    }
    
    public static void calculateCustomerCont(){
        recordToProcessMap.put('Customer Contribution',
                               ProformaDetailPNLFormulaFactory.calculateCustomerCont('Customer Contribution', profmId,recordToProcessMap));
                               
		recordToProcessMap.put('Customer Contribution % NNS (38% Target)',
                               ProformaDetailPNLFormulaFactory.calculateCustomerContTotal('Customer Contribution % NNS (38% Target)', 
                                                                                     profmId, recordToProcessMap.get('Customer Contribution'),
                                                                                            recordToProcessMap.get('Net Net Sales Total')));
    }
    
    public static void calculateFixedDistributn(){
        recordToProcessMap.put('Fixed Distribution Expense',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('Fixed Distribution Expense', profmId,
                                                                                     productVsFixedExp.get('FIXED DISTRIBUTION EXPENSE'),
                                                                                     recordToProcessMap.get('Net Net Sales Total')));
    }                          
	
    public static void calculateGlobe(){
    	recordToProcessMap.put('MOGE/GLOBE',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('MOGE/GLOBE', 
                                                                                     profmId, productVsFixedExp.get('MOGE/GLOBE'),
                                                                                     recordToProcessMap.get('Net Net Sales Total')));
    }
    
    public static void calculateOtherFixed(){
    	recordToProcessMap.put('Other Fixed Costs',
                               ProformaDetailPNLFormulaFactory.calculateFixedExpense('Other Fixed Costs', 
                                                                                     profmId, productVsFixedExp.get('OTHER FIXED COSTS'),
                                                                                     recordToProcessMap.get('Net Net Sales Total')));
    }
    
    public static void calculateOP1(){
        recordToProcessMap.put('OP1',
                               ProformaDetailPNLFormulaFactory.calculateOP1('OP1', profmId,recordToProcessMap));
                               
		recordToProcessMap.put('OP1 % NNS',
                               ProformaDetailPNLFormulaFactory.calculateOP1NNS('OP1 % NNS', 
                                                                                     profmId, recordToProcessMap.get('OP1'),
                                                                                            recordToProcessMap.get('Net Net Sales Total')));
    }
}