public with sharing class RevenueGrowthLWCHelper {
    
    public static boolean updateRecords(String dealId){
        Boolean isUpdate = false;
        try{
        List<Revenue_Growth__c> updateRecords = new List<Revenue_Growth__c>();
            updateRecords = [select Id, deal__r.Proforma__c,deal__r.recordType.DeveloperName,Product_Category__c,Compound_type__c, 
                             Annual_Revenue__c, Avg_Weekly_LBS__c,Annual_LBS__c,Flow_ByPass_DateTime__c                                                     
                             from Revenue_Growth__c where Deal__c = :dealId];
        
        if(updateRecords.Size() > 0) {            
            Revenue_Calculator__c rcRecord = getRevenueCalculator(updateRecords[0].deal__r.Proforma__c,updateRecords[0].deal__r.recordType.DeveloperName);
            Map<String,Decimal> brandVsProfolioAvg = getProfolioAvg();
            isUpdate = true;
            for(Revenue_Growth__c rec : updateRecords) {
                Decimal value = 0;
                if(updateRecords[0].deal__r.recordType.developername.contains('New')){                        
                    if(rec.Product_Category__c == 'SBUX'){
                        value = ((rcRecord.SBUX_Units_lbs_per_week__c!=null? rcRecord.SBUX_Units_lbs_per_week__c :0 ) 
                                 * rcRecord.Operational_Weeks_Per_Year__c);
                    } else if(rec.Product_Category__c == 'SBC'){
                        value = ((rcRecord.SBC_Units_lbs_per_week__c!=null? rcRecord.SBC_Units_lbs_per_week__c :0 )
                                 * rcRecord.Operational_Weeks_Per_Year__c);
                    } else if(rec.Product_Category__c == 'Paper'){
                        value = rcRecord.Est_1st_Yr_Revenue_Paper__c;
                    } else if(rec.Product_Category__c == 'Other'){
                        value = rcRecord.Est_1st_Yr_Revenue_Other__c;
                    } else if(rec.Product_Category__c == 'Teavana'){
                        value = rcRecord.Est_1st_Yr_Revenue_Teavana__c;
                    } else if(rec.Product_Category__c == 'Beverage'){
                        value = rcRecord.Est_1st_Yr_Revenue_Frappuccino__c+rcRecord.Est_1st_Yr_Revenue_Non_Dairy__c
                            +rcRecord.Est_1st_Yr_Revenue_Refreshers__c+rcRecord.Est_1st_Yr_Revenue_Syrups_Sauces__c;
                    } else if(rec.Product_Category__c == 'SBUX KCup'){
                        value = rcRecord.Est_1st_Yr_Revenue_K_Cup__c;
                    } else if(rec.Product_Category__c == 'SBC KCup'){
                        value = rcRecord.Est_1st_Yr_Revenue_SBC_K_Cup__c;
                    } else if(rec.Product_Category__c == 'Equipment'){
                        value = rcRecord.Est_1st_Yr_Revenue_Equipment__c;
                    } else if(rec.Product_Category__c == 'SBUX Cold Brew'){
                        value = rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Co__c+rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Po__c;
                    }
                    rec.Yr_1__c = (value != null ? value : 0);
                } else {                    
                    Decimal totalCoffee = (rcRecord.SBC_Annual_Pounds__c!=null?rcRecord.SBC_Annual_Pounds__c:0) 
                        + (rcRecord.SBUX_Annual_Pounds__c!=null?rcRecord.SBUX_Annual_Pounds__c:0);
                    if(rec.Compound_type__c == 'Coffee'){
                        if(rec.Product_Category__c  == 'SBUX'){                             
                            system.debug('SBUX Annual_LBS__c'+rcRecord.SBUX_Annual_Pounds__c);
                            value = rcRecord.SBUX_Annual_Pounds__c;
                        } else if(rec.Product_Category__c  == 'SBC'){                            
                            system.debug('SBC Annual_LBS__c'+rcRecord.SBC_Annual_Pounds__c);
                            value = rcRecord.SBC_Annual_Pounds__c;
                        }
                        rec.Annual_LBS__c = (value!=null? value: 0);
                        rec.Avg_Weekly_LBS__c = rec.Annual_LBS__c/rcRecord.Operational_Weeks_Per_Year__c;
                    } else if(rec.Compound_type__c == 'Non Coffee'){
                        rec.Annual_Revenue__c = 0;
                        if(rec.Product_Category__c  == 'Paper'){
                            value = rcRecord.Yr_Revenue_Paper__c;
                        } else if(rec.Product_Category__c  == 'Other'){
                            value = rcRecord.Yr_Revenue_Other__c;
                        } else if(rec.Product_Category__c == 'Teavana'){
                            value = rcRecord.Yr_Revenue_Teavana__c;
                        } else if(rec.Product_Category__c  == 'Beverage'){
                            value = rcRecord.Yr_Revenue_Beverage__c;
                        } else if(rec.Product_Category__c  == 'SBUX KCup'){
                            value = rcRecord.Yr_Revenue_SBUX_K_Cup__c;
                        } else if(rec.Product_Category__c  == 'SBC KCup'){
                            value = rcRecord.Yr_Revenue_SBC_K_Cup__c;
                        } else if(rec.Product_Category__c == 'Equipment'){
                            value = rcRecord.Yr_Revenue_Equipment__c;
                        } else if(rec.Product_Category__c  == 'SBUX Cold Brew'){
                            value = rcRecord.Yr_Revenue_SBUX_Cold_Brew__c;
                        } 
                        system.debug('Annual_Revenue__c'+value);
                        rec.Annual_Revenue__c = (value!=null? value: 0);
                        if(rec.Annual_Revenue__c != 0 ){
                            rec.Deal_Attach_R_G_LB__c = totalCoffee/rec.Annual_Revenue__c;
                        }
                        if(!brandVsProfolioAvg.isEmpty() && brandVsProfolioAvg.containsKey(rec.Product_Category__c )){
                            rec.Portfolio_Average_Attach_R_G_LB__c =brandVsProfolioAvg.get(rec.Product_Category__c );                            
                        }                       
                    }
                }
                if(rec.Compound_type__c == 'Coffee'){                
                    rec.Flow_ByPass_DateTime__c	= DateTime.Now();
                }
            }
            
            update updateRecords;
        }
        return isUpdate;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static void createRecords(String dealId){
        try {
            List<Proforma_Product_Type__mdt> productMixList = [Select MasterLabel, Product_Mix__c from Proforma_Product_Type__mdt 
                                                               where Active__c = true];
            List<Deal__c> dealRecordName = [Select id,Proforma__c,recordType.developername,Proforma__r.Deal_Type__c from Deal__c
                                            where Id = :dealId Limit 1];
            Id revenueGrowthRecordType = getRecordType(dealRecordName[0].recordType.developername);
            Revenue_Calculator__c rcRecord = getRevenueCalculator(dealRecordName[0].Proforma__c,dealRecordName[0].recordType.developername);
            Map<String,Decimal> brandVsProfolioAvg = getProfolioAvg();
            
            List<Revenue_Growth__c> revenueGrowthList = new List<Revenue_Growth__c>();            
            Revenue_Growth__c revenueGrowthRecord;
            
            for(Proforma_Product_Type__mdt mdt : productMixList){
                revenueGrowthRecord = new Revenue_Growth__c();
                revenueGrowthRecord.Product_Category__c = mdt.MasterLabel;
                revenueGrowthRecord.Compound_type__c = mdt.Product_Mix__c;
                Decimal value = 0;
                if(dealRecordName[0].recordType.developername.contains('New')){                        
                    if(mdt.MasterLabel == 'SBUX'){
                        value = ((rcRecord.SBUX_Units_lbs_per_week__c!=null? rcRecord.SBUX_Units_lbs_per_week__c :0 ) 
                                 * rcRecord.Operational_Weeks_Per_Year__c);
                    } else if(mdt.MasterLabel == 'SBC'){
                        value = ((rcRecord.SBC_Units_lbs_per_week__c!=null? rcRecord.SBC_Units_lbs_per_week__c :0 )
                                 * rcRecord.Operational_Weeks_Per_Year__c);
                    } else if(mdt.MasterLabel == 'Paper'){
                        value = rcRecord.Est_1st_Yr_Revenue_Paper__c;
                    } else if(mdt.MasterLabel == 'Other'){
                        value = rcRecord.Est_1st_Yr_Revenue_Other__c;
                    } else if(mdt.MasterLabel == 'Teavana'){
                        value = rcRecord.Est_1st_Yr_Revenue_Teavana__c;
                    } else if(mdt.MasterLabel == 'Beverage'){
                        value = rcRecord.Est_1st_Yr_Revenue_Frappuccino__c+rcRecord.Est_1st_Yr_Revenue_Non_Dairy__c
                            +rcRecord.Est_1st_Yr_Revenue_Refreshers__c+rcRecord.Est_1st_Yr_Revenue_Syrups_Sauces__c;
                    } else if(mdt.MasterLabel == 'SBUX KCup'){
                        value = rcRecord.Est_1st_Yr_Revenue_K_Cup__c;
                    } else if(mdt.MasterLabel == 'SBC KCup'){
                        value = rcRecord.Est_1st_Yr_Revenue_SBC_K_Cup__c;
                    } else if(mdt.MasterLabel == 'Equipment'){
                        value = rcRecord.Est_1st_Yr_Revenue_Equipment__c;
                    } else if(mdt.MasterLabel == 'SBUX Cold Brew'){
                        value = rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Co__c+rcRecord.Est_1st_Yr_Revenue_SBUX_Cold_Brew_Po__c;
                    }
                    revenueGrowthRecord.Yr_1__c = (value != null ? value : 0);
                    revenueGrowthRecord.Yr_2_Growth_over_Yr_1__c = 0;
                    revenueGrowthRecord.Yr_3_Growth_over_Yr_2__c = 0;
                    revenueGrowthRecord.Yr_4_Growth_over_Yr_3__c = 0;
                    revenueGrowthRecord.Yr_5_Growth_over_Yr_4__c = 0;  
                    revenueGrowthRecord.Core_Listpricing__c = 0;
                    revenueGrowthRecord.Specialty_Listpricing__c = 0;
                    revenueGrowthRecord.Limited_Listpricing__c = 0;
                    revenueGrowthRecord.Core_Discountedpricing__c = 0;
                    revenueGrowthRecord.Specialty_Discountedpricing__c = 0;
                    revenueGrowthRecord.Limited_Discountedpricing__c = 0;
                    revenueGrowthRecord.Weighted_Avg_Discountedpricing__c = 0;
                    revenueGrowthRecord.Weighted_Avg_Listpricing__c = 0;
                } else {                    
                    Decimal totalCoffee = (rcRecord.SBC_Annual_Pounds__c!=null?rcRecord.SBC_Annual_Pounds__c:0) 
                        + (rcRecord.SBUX_Annual_Pounds__c!=null?rcRecord.SBUX_Annual_Pounds__c:0);
                    if(mdt.Product_Mix__c == 'Coffee'){
                        if(mdt.MasterLabel == 'SBUX'){                             
                            system.debug('SBUX Annual_LBS__c'+rcRecord.SBUX_Annual_Pounds__c);
                            value = rcRecord.SBUX_Annual_Pounds__c;
                        } else if(mdt.MasterLabel == 'SBC'){                            
                            system.debug('SBC Annual_LBS__c'+rcRecord.SBC_Annual_Pounds__c);
                            value = rcRecord.SBC_Annual_Pounds__c;
                        }
                        revenueGrowthRecord.Annual_LBS__c = (value!=null? value: 0);
                        revenueGrowthRecord.Avg_Weekly_LBS__c = revenueGrowthRecord.Annual_LBS__c/rcRecord.Operational_Weeks_Per_Year__c;
                    } else if(mdt.Product_Mix__c == 'Non Coffee'){
                        revenueGrowthRecord.Annual_Revenue__c = 0;
                        if(mdt.MasterLabel == 'Paper'){
                            value = rcRecord.Yr_Revenue_Paper__c;
                        } else if(mdt.MasterLabel == 'Other'){
                            value = rcRecord.Yr_Revenue_Other__c;
                        } else if(mdt.MasterLabel == 'Teavana'){
                            value = rcRecord.Yr_Revenue_Teavana__c;
                        } else if(mdt.MasterLabel == 'Beverage'){
                            value = rcRecord.Yr_Revenue_Beverage__c;
                        } else if(mdt.MasterLabel == 'SBUX KCup'){
                            value = rcRecord.Yr_Revenue_SBUX_K_Cup__c;
                        } else if(mdt.MasterLabel == 'SBC KCup'){
                            value = rcRecord.Yr_Revenue_SBC_K_Cup__c;
                        } else if(mdt.MasterLabel == 'Equipment'){
                            value = rcRecord.Yr_Revenue_Equipment__c;
                        } else if(mdt.MasterLabel == 'SBUX Cold Brew'){
                            value = rcRecord.Yr_Revenue_SBUX_Cold_Brew__c;
                        } 
                        system.debug('Annual_Revenue__c'+value);
                        revenueGrowthRecord.Annual_Revenue__c = (value!=null? value: 0);
                        if(revenueGrowthRecord.Annual_Revenue__c != 0 ){
                            revenueGrowthRecord.Deal_Attach_R_G_LB__c = totalCoffee/revenueGrowthRecord.Annual_Revenue__c;
                        }
                        if(!brandVsProfolioAvg.isEmpty() && brandVsProfolioAvg.containsKey(mdt.MasterLabel)){
                            revenueGrowthRecord.Portfolio_Average_Attach_R_G_LB__c =brandVsProfolioAvg.get(mdt.MasterLabel);                            
                        }                       
                    }
                }
                if(mdt.Product_Mix__c == 'Coffee'){ 
                    //Added as a part of NCPSL-20901
                    if(dealRecordName[0].Proforma__r.Deal_Type__c == 'Office Coffee'){
                        revenueGrowthRecord.Core__c = 100;
                        revenueGrowthRecord.Specialty__c = 0;
                        revenueGrowthRecord.Limited__c = 0;
                    }
                    else if(dealRecordName[0].Proforma__r.Deal_Type__c == 'Foodservice'){             
                        revenueGrowthRecord.Core__c = 90;
                        revenueGrowthRecord.Specialty__c = 10;
                        revenueGrowthRecord.Limited__c = 0;
                        //end    
                    } 
                }
                revenueGrowthRecord.Deal__c = dealId;
                revenueGrowthRecord.RecordTypeId = revenueGrowthRecordType;
                RevenueGrowthList.add(revenueGrowthRecord);
            }
            insert RevenueGrowthList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //To Fetch RecordType Id of Revenue Growth
    public static Id getRecordType(String recordTypeName){        
        Id recordTypeId;
        if(recordTypeName == 'New_Deal'){
            recordTypeId = Schema.SObjectType.Revenue_Growth__c.getRecordTypeInfosByDeveloperName().get('New_Deal_Revenue_Growth').getRecordTypeId();
        } else {
            recordTypeId = Schema.SObjectType.Revenue_Growth__c.getRecordTypeInfosByDeveloperName().get('Existing_Deal_Revenue_Growth').getRecordTypeId();
        }
        return recordTypeId;
    }
    
    //To Fetch Profolio Avg Values from Finance constant
    public static Map<String,Decimal> getProfolioAvg(){        
        Map<String,Decimal> brandVsConstants = new Map<String,Decimal>();
        for(Finance_Constants__c fc : [Select Id, Name, Portfolio_Average_Attach_R_G_LB__c From Finance_Constants__c
                                       Where Description__c = 'Portfolio Average']){
                                           brandVsConstants.put(fc.Name, fc.Portfolio_Average_Attach_R_G_LB__c);
                                       }
        return brandVsConstants;
    }
    
    //fetch RevenueCalculator fields as Revenue Growth recordTypeName
    public static Revenue_Calculator__c getRevenueCalculator(id proformaId, String recordTypeName){
        List<Revenue_Calculator__c> revenueRecord = new List<Revenue_Calculator__c>();
        if(recordTypeName.contains('New')){
            revenueRecord = [Select id,Operational_Weeks_Per_Year__c,SBUX_Units_lbs_per_week__c,SBC_Units_lbs_per_week__c,Est_1st_Yr_Revenue_Other__c,
                             Est_1st_Yr_Revenue_Paper__c,Est_1st_Yr_Revenue_Teavana__c,Est_1st_Yr_Revenue_Frappuccino__c,Est_1st_Yr_Revenue_Non_Dairy__c,
                             Est_1st_Yr_Revenue_Refreshers__c,Est_1st_Yr_Revenue_Syrups_Sauces__c,Est_1st_Yr_Revenue_K_Cup__c,Est_1st_Yr_Revenue_SBC_K_Cup__c,
                             Est_1st_Yr_Revenue_Equipment__c,Est_1st_Yr_Revenue_SBUX_Cold_Brew_Co__c,Est_1st_Yr_Revenue_SBUX_Cold_Brew_Po__c                   
                             from revenue_Calculator__c where proforma_Name__c = :proformaId];
            
        }else if(recordTypeName.contains('Existing')){
            revenueRecord = [Select id,Operational_Weeks_Per_Year__c,SBC_Annual_Pounds__c,SBUX_Annual_Pounds__c,Yr_Revenue_Paper__c,Yr_Revenue_Other__c,
                             Yr_Revenue_Teavana__c,Yr_Revenue_Beverage__c,Yr_Revenue_SBC_K_Cup__c,Yr_Revenue_SBUX_K_Cup__c,
                             Yr_Revenue_Equipment__c,Yr_Revenue_SBUX_Cold_Brew__c,Yr_Revenue_SBC__c,Yr_Revenue_SBUX__c 
                             from revenue_Calculator__c where proforma_Name__c = :proformaId];
        }
        
        return revenueRecord[0];
    }
    
    //Calculate Remaining dependent fields of Revenue Growth and Revenue Calculator
    @InvocableMethod(label='Calculate DiscountPercentage' description='Calculate DiscountPercentage' category='Revenue Growth')
    public static void calculateDiscountPercentage(List<String> dealId){
        if(!dealId.isEmpty()){
            String dealType='';
            Decimal SBUX_weightListprice = 0;
            Decimal SBC_weightListprice = 0;
            
            try{
                Deal__c dealRecord = [select Proforma__c,Proforma__r.Deal_Type__c,recordType.Name from Deal__c where id = :dealId[0]];
                if(dealRecord.Proforma__r.deal_Type__c == 'Foodservice'){
                    dealType = 'FS';
                } else if(dealRecord.Proforma__r.deal_Type__c  == 'Office Coffee'){
                    dealType = 'OCS';
                }
                String searchStr = '%'+dealType;
                Map<String,Finance_Constants__c> brandVsFinanceConstant = new Map<String,Finance_Constants__c>();
                for(Finance_Constants__c fc:[select id, Name, FS_Core__c,FS_Specialty__c,FS_Limited__c from Finance_Constants__c where
                                             name like :searchStr]){
                                                 brandVsFinanceConstant.put(fc.name,fc);
                                             }
                
                Map<String,Customer_Trade__c> brandVsDiscount = new Map<String,Customer_Trade__c>();
                for(Customer_Trade__c ct:[select Id,Product_Category__c, Proposed_Discount_Off_List__c from Customer_Trade__c
                                          where deal__c = :dealId[0]]){
                                              brandVsDiscount.put(ct.Product_Category__c,ct);
                                          }
                
                List<Revenue_Growth__c> updateRecords = [Select id, Core__c,Specialty__c,Limited__c,Total__c,Product_Category__c, Core_Listpricing__c, 
                                                         Limited_Listpricing__c, Specialty_Listpricing__c, Weighted_Avg_Listpricing__c, 
                                                         Core_Discountedpricing__c, Limited_Discountedpricing__c, Specialty_Discountedpricing__c, 
                                                         Weighted_Avg_Discountedpricing__c , Flow_ByPass_DateTime__c
                                                         from Revenue_Growth__c 
                                                         where deal__c = :dealId[0] and Compound_Type__c = 'Coffee'];
                //Calculate list price and discount price
                for(Revenue_Growth__c rg : updateRecords){
                    String constName = rg.Product_Category__c+' '+dealType;
                    Finance_Constants__c fcrecord = brandVsFinanceConstant.get(constName);
                    if(fcrecord != null){
                        rg.Core_Listpricing__c = fcrecord.FS_Core__c;
                        rg.Specialty_Listpricing__c = fcrecord.FS_Specialty__c;
                        if(fcrecord.FS_Limited__c != null){
                            rg.Limited_Listpricing__c = fcrecord.FS_Limited__c;   
                        } else {                        
                            rg.Limited_Listpricing__c = 0;   
                        }
                        
                        Customer_Trade__c ctRecord = brandVsDiscount.get(rg.Product_Category__c);
                        rg.Core_Discountedpricing__c = (rg.Core_Listpricing__c -(rg.Core_Listpricing__c*ctRecord?.Proposed_Discount_Off_List__c)/100).setScale(2);                
                        rg.Specialty_Discountedpricing__c = (rg.Specialty_Listpricing__c -(rg.Specialty_Listpricing__c*ctRecord?.Proposed_Discount_Off_List__c)/100).setScale(2);                
                        rg.Limited_Discountedpricing__c = (rg.Limited_Listpricing__c -(rg.Limited_Listpricing__c*ctRecord?.Proposed_Discount_Off_List__c)/100).setScale(2);
                        
                        if(rg.Product_Category__c == 'SBUX'){
                            if(rg.Limited_Listpricing__c == 0){
                                rg.Weighted_Avg_Listpricing__c = (((rg.Core__c/100)*rg.Core_Listpricing__c)+
                                    ((rg.Specialty__c/100)*rg.Specialty_Listpricing__c)).setScale(2);
                                if(dealRecord.recordType.Name.contains('New') && rg.Total__c != 100){
                                    rg.Weighted_Avg_Discountedpricing__c = 0;                        
                                } else {
                                    rg.Weighted_Avg_Discountedpricing__c = (((rg.Core__c/100)*rg.Core_Discountedpricing__c)+
                                        ((rg.Specialty__c/100)*rg.Specialty_Discountedpricing__c)).setScale(2);
                                }                            
                            } else {
                                rg.Weighted_Avg_Listpricing__c =  (((rg.Core__c/100)*rg.Core_Listpricing__c)+
                                    ((rg.Specialty__c/100)*rg.Specialty_Listpricing__c)+
                                    ((rg.Limited__c/100)*rg.Limited_Listpricing__c)).setScale(2);
                                if(dealRecord.recordType.Name.contains('New') && rg.Total__c != 100){
                                    rg.Weighted_Avg_Discountedpricing__c = 0;                        
                                } else {
                                    rg.Weighted_Avg_Discountedpricing__c = (((rg.Core__c/100)*rg.Core_Discountedpricing__c)+
                                        ((rg.Specialty__c/100)*rg.Specialty_Discountedpricing__c)+
                                        ((rg.Limited__c/100)*rg.Limited_Discountedpricing__c)).setScale(2);
                                    
                                }
                            }
                            if(dealRecord.recordType.Name.contains('Existing')){
                                SBUX_weightListprice = rg.Weighted_Avg_Listpricing__c;
                            }
                        } else if(rg.Product_Category__c == 'SBC'){
                            if(rg.Total__c != 100){
                                rg.Weighted_Avg_Listpricing__c = 0;
                                rg.Weighted_Avg_Discountedpricing__c = 0;
                            } else {
                                rg.Weighted_Avg_Listpricing__c = (((rg.Core__c/100)*rg.Core_Listpricing__c)+
                                    ((rg.Specialty__c/100)*rg.Specialty_Listpricing__c)).setScale(2);
                                rg.Weighted_Avg_Discountedpricing__c = (((rg.Core__c/100)*rg.Core_Discountedpricing__c)+
                                    ((rg.Specialty__c/100)*rg.Specialty_Discountedpricing__c)).setScale(2);
                            }                    
                            if(dealRecord.recordType.Name.contains('Existing')){
                                SBC_weightListprice = rg.Weighted_Avg_Listpricing__c;
                            }
                        }
                    }
                    rg.Flow_ByPass_DateTime__c = Datetime.Now();
                }
                update updateRecords;
                if(dealRecord.recordType.Name.contains('Existing')){
                    //Calculate RevenueCalculator Existing Business Revenue values of SBUX,SBC
                    Revenue_Calculator__c rcRecord = getRevenueCalculator(dealRecord.Proforma__c,dealRecord.recordType.Name);
                    rcRecord.Yr_Revenue_SBC__c = ((rcRecord.SBC_Annual_Pounds__c != null?rcRecord.SBC_Annual_Pounds__c:0) * (SBC_weightListprice != null?SBC_weightListprice:0)).setScale(2);
                    rcRecord.Yr_Revenue_SBUX__c =((rcRecord.SBUX_Annual_Pounds__c != null?rcRecord.SBUX_Annual_Pounds__c:0) * (SBUX_weightListprice != null?SBUX_weightListprice:0)).setScale(2);                
                    update rcRecord;
                }
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
            
        }
    }
}