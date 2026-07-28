public class ProformaDetailPNLFormulaFactory {
    
    public static List<Detail_P_L_Projection__c> customerDiscountList = new List<Detail_P_L_Projection__c>();
    public static List<Detail_P_L_Projection__c> allowanceList = new List<Detail_P_L_Projection__c>();    
    public static List<Detail_P_L_Projection__c> cogsProductList = new List<Detail_P_L_Projection__c>();
    public static Map<String, String> subTypeVsType = 
        new Map<String, String>{'SBUX Coffee' => 'Total Coffee Pounds', 'SBC Coffee' => 'Total Coffee Pounds', 'Sales' => 'Net Proceeds of Sales', 'Discount' => 'Customer Discount',
                                                                               'Dist Fees FS' => 'Total Allowances (Trade, Dist Fees, Cash Disc)', 
                                                                                      'Dist Fees OCS' => 'Total Allowances (Trade, Dist Fees, Cash Disc)', 'Product COGS' => 'Total Product COGS'};
        
    //Initialize a record
	public static Detail_P_L_Projection__c initializeDetailRecord(String name,String subtype,String proformaId){
        Detail_P_L_Projection__c record = new Detail_P_L_Projection__c();
        record.Name = name;
        record.Sub_Type__c = subtype;
        record.Proforma__c = proformaId;
        if(!String.isEmpty(subtype)){
            record.Type__c = subTypeVsType.get(subtype);
        }
        record.Rolling_12_Annual__c = 0.00;
        record.New_Deal_Year_1__c = 0.00;
        record.New_Deal_Year_2__c = 0.00;
        record.New_Deal_Year_3__c = 0.00;
        record.New_Deal_Year_4__c = 0.00;
        record.New_Deal_Year_5__c = 0.00;
        
        return record;
    }
    
    //Calculation for Total Coffee Pounds Calculation Start    
    public static decimal calculateCoreCoffeePounds(Boolean isNew,revenue_growth__c instance){
        Decimal value = 0; 
        if(instance != null && instance.Core__c != null){
            if(isNew && instance.Yr_1__c != null){
                value = instance.Yr_1__c * (instance.Core__c/100);
            } else if(!isNew && instance.Annual_LBS__c != null){
                value = instance.Annual_LBS__c * (instance.Core__c/100);
            }
        }
        return value;
    }
       
    public static decimal calculateSpecialtyCoffeePounds(Boolean isNew,revenue_growth__c instance){
        Decimal value = 0; 
        if(instance != null && instance.Specialty__c != null){
            if(isNew && instance.Yr_1__c != null){
                value = instance.Yr_1__c * (instance.Specialty__c/100);
            } else if(!isNew && instance.Annual_LBS__c != null){
                value = instance.Annual_LBS__c * (instance.Specialty__c/100);
            }
        }
        return value;
    }
    
    public static decimal calculateLimitedCoffeePounds(Boolean isNew,revenue_growth__c instance){
        Decimal value = 0; 
        if(instance != null && instance.Limited__c != null){
            if(isNew && instance.Yr_1__c != null){
                value = instance.Yr_1__c * (instance.Limited__c/100);
            } else if(!isNew && instance.Annual_LBS__c != null){
                value = instance.Annual_LBS__c * (instance.Limited__c/100);
            }
        }
        return value;
    }
    
    public static decimal calculateMixCoffeePounds(Integer dealTerm, Detail_P_L_Projection__c rec,Detail_P_L_Projection__c mixTotal, decimal mixPercent){
        if(rec != null && mixTotal != null && mixPercent != 0){
            if(dealTerm >= 2){
                rec.New_Deal_Year_2__c = ((mixTotal.New_Deal_Year_2__c * mixPercent)/100);
            } 
            if(dealTerm >= 3){
                rec.New_Deal_Year_3__c = ((mixTotal.New_Deal_Year_3__c * mixPercent)/100);
            }
            if(dealTerm == 5){
                rec.New_Deal_Year_4__c = ((mixTotal.New_Deal_Year_4__c * mixPercent)/100);
            }
            if(dealTerm == 5){
                rec.New_Deal_Year_5__c = ((mixTotal.New_Deal_Year_5__c * mixPercent)/100);
            }
        } else {
            rec.New_Deal_Year_2__c = 0;
            rec.New_Deal_Year_3__c = 0;
            rec.New_Deal_Year_4__c = 0;
            rec.New_Deal_Year_5__c = 0;
        }
        return 0.0;
    }
    
    public static decimal calculateCoffeeMix2to5Years(decimal prevVal, revenue_growth__c instance,integer year){
        if(prevVal != null){
            Decimal value = 0; 
            if(instance != null){
                switch on year {
                    when 2 {
                        value = instance.Yr_2_Growth_over_Yr_1__c!=null?(instance.Yr_2_Growth_over_Yr_1__c/100):0;
                    }
                    when 3 {
                        value = instance.Yr_3_Growth_over_Yr_2__c!=null?(instance.Yr_3_Growth_over_Yr_2__c/100):0;
                    }
                    when 4 {
                        value = instance.Yr_4_Growth_over_Yr_3__c!=null?(instance.Yr_4_Growth_over_Yr_3__c/100):0;
                    }
                    when 5 {
                        value = instance.Yr_5_Growth_over_Yr_4__c!=null?(instance.Yr_5_Growth_over_Yr_4__c/100):0;
                    }
                    when else {
                        return value = 0;
                    }
                }
            }
            return prevVal * (1+value);
        } else {
            return 0;
        }
    }
    
    public static Map<string,decimal> calculateTotalCoffeePounds2to5Years(revenue_growth__c instance){ 
        Map<string,decimal> yearVsCoffeePound = new Map<string,decimal>();
        Decimal year2 = instance != null?(instance.Yr_1__c *(1+ instance.Yr_2_Growth_over_Yr_1__c/100)):0; 
        yearVsCoffeePound.put('Yr2',year2);
        Decimal year3 = instance != null?(year2 *(1+ instance.Yr_3_Growth_over_Yr_2__c/100)):0; 
        yearVsCoffeePound.put('Yr3',year3);
        Decimal year4 = instance != null?(year3 *(1+ instance.Yr_4_Growth_over_Yr_3__c/100)):0;
        yearVsCoffeePound.put('Yr4',year4);
        Decimal year5 = instance != null?(year4 *(1+ instance.Yr_5_Growth_over_Yr_4__c/100)):0; 
        yearVsCoffeePound.put('Yr5',year5);
        return yearVsCoffeePound;
    }
    //END
    
    //Net Proceeds of Sales Calculation Start
    //SBUX or SBC Coffee Mix Year1 and Rolling 12 Sales value calculation
    public static decimal calculateCofMixYear1Sales(Boolean isNew,revenue_growth__c instance){
        Decimal value = 0; 
        if(instance != null && instance.Weighted_Avg_Listpricing__c != null){
            if(isNew && instance.Yr_1__c != null){
                value = instance.Yr_1__c * instance.Weighted_Avg_Listpricing__c;
            } else if(!isNew && instance.Annual_LBS__c != null){
                value = instance.Annual_LBS__c * instance.Weighted_Avg_Listpricing__c;
            }
        }
        return value;
    }
    
    public static decimal calculateCofMix2to5Year(Decimal prevVal, revenue_growth__c instance){
        if(prevVal != null && instance != null && instance.Weighted_Avg_Listpricing__c != null){
            return prevVal * instance.Weighted_Avg_Listpricing__c;
        } else {
            return 0;
        }
    }
    
    //Paper, kCup, etc Non Coffee Mix Year1 and Rolling 12 Sales value calculation 
    public static decimal calculateNonCofMixYear1Sales(Boolean isNew,revenue_growth__c instance){
        Decimal value = 0;
        if(instance != null){
            if(isNew && instance.Yr_1__c != null){
                value = instance.Yr_1__c;
            } else if(!isNew && instance.Annual_Revenue__c != null){
                value = instance.Annual_Revenue__c;
            }
        }
        return value;
    }
    
    public static decimal calculateNonCofMixYear2to5Year(decimal prevVal, Integer year,revenue_growth__c instance){
        if(prevVal != null){
            Decimal value = 0; 
            if(instance != null){
                switch on year {
                    when 2 {
                        value = instance.Yr_2_Growth_over_Yr_1__c!=null?(instance.Yr_2_Growth_over_Yr_1__c/100):0;
                    }
                    when 3 {
                        value = instance.Yr_3_Growth_over_Yr_2__c!=null?(instance.Yr_3_Growth_over_Yr_2__c/100):0;
                    }
                    when 4 {
                        value = instance.Yr_4_Growth_over_Yr_3__c!=null?(instance.Yr_4_Growth_over_Yr_3__c/100):0;
                    }
                    when 5 {
                        value = instance.Yr_5_Growth_over_Yr_4__c!=null?(instance.Yr_5_Growth_over_Yr_4__c/100):0;
                    }
                    when else {
                        return value = 0;
                    }
                }
            }
            return prevVal * (1+value);
        } else {
            return 0;
        }
    }

	public static Detail_P_L_Projection__c calculateMiscDiscount(String name,String proformaId,Detail_P_L_Projection__c detail,decimal exCustTrade, decimal newCustTrade){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,'Discount',proformaId);            
        if(detail != null){
            if(detail.Rolling_12_Annual__c!= null && exCustTrade!=null) {
                record.Rolling_12_Annual__c = detail.Rolling_12_Annual__c * exCustTrade;
            }
            if(newCustTrade!=null){
                record.New_Deal_Year_1__c = (detail.New_Deal_Year_1__c!=null?detail.New_Deal_Year_1__c:0) * newCustTrade;
                record.New_Deal_Year_2__c = (detail.New_Deal_Year_2__c!=null?detail.New_Deal_Year_2__c:0) * newCustTrade;
                record.New_Deal_Year_3__c = (detail.New_Deal_Year_3__c!=null?detail.New_Deal_Year_3__c:0) * newCustTrade;
                record.New_Deal_Year_4__c = (detail.New_Deal_Year_4__c!=null?detail.New_Deal_Year_4__c:0) * newCustTrade;
                record.New_Deal_Year_5__c = (detail.New_Deal_Year_5__c!=null?detail.New_Deal_Year_5__c:0) * newCustTrade;
            }
        }
        customerDiscountList.add(record);
         return record;        
    }
    
    public static Detail_P_L_Projection__c calculateNonCoffeeRebateDiscount(String name,String proformaId,Detail_P_L_Projection__c teavana,Detail_P_L_Projection__c npsNonCoff,decimal exCustTrade, decimal newCustTrade){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,'Discount',proformaId);            
        if(teavana != null && npsNonCoff != null){
            Decimal exRebate = (exCustTrade!=null?exCustTrade:0);
          	record.Rolling_12_Annual__c = ((npsNonCoff.Rolling_12_Annual__c!=null?npsNonCoff.Rolling_12_Annual__c:0) 
                                           - (teavana.Rolling_12_Annual__c!=null?teavana.Rolling_12_Annual__c:0)) * exRebate;
            Decimal newRebate = (newCustTrade!=null?newCustTrade:0);
            record.New_Deal_Year_1__c = ((npsNonCoff.New_Deal_Year_1__c!=null?npsNonCoff.New_Deal_Year_1__c:0) 
                                           - (teavana.New_Deal_Year_1__c!=null?teavana.New_Deal_Year_1__c:0)) * newRebate;
            record.New_Deal_Year_2__c = ((npsNonCoff.New_Deal_Year_2__c!=null?npsNonCoff.New_Deal_Year_2__c:0) 
                                           - (teavana.New_Deal_Year_2__c!=null?teavana.New_Deal_Year_2__c:0)) * newRebate;
            record.New_Deal_Year_3__c = ((npsNonCoff.New_Deal_Year_3__c!=null?npsNonCoff.New_Deal_Year_3__c:0) 
                                           - (teavana.New_Deal_Year_3__c!=null?teavana.New_Deal_Year_3__c:0)) * newRebate;
            record.New_Deal_Year_4__c = ((npsNonCoff.New_Deal_Year_4__c!=null?npsNonCoff.New_Deal_Year_4__c:0) 
                                           - (teavana.New_Deal_Year_4__c!=null?teavana.New_Deal_Year_4__c:0)) * newRebate;
            record.New_Deal_Year_5__c = ((npsNonCoff.New_Deal_Year_5__c!=null?npsNonCoff.New_Deal_Year_5__c:0) 
                                           - (teavana.New_Deal_Year_5__c!=null?teavana.New_Deal_Year_5__c:0)) * newRebate;
        }
         customerDiscountList.add(record);
         return record;        
    }
    
    public static Detail_P_L_Projection__c calculateLumpSumDiscount(String name,String proformaId,decimal exLumpSum, decimal newLumpSum,decimal ongoingLumpSum){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,'Discount',proformaId);            
        Boolean existing = !CalculateProformaDetailPNLController.isNew;
        Integer term = CalculateProformaDetailPNLController.dealTerm;
        if(existing){
            record.Rolling_12_Annual__c = exLumpSum;
        }
        record.New_Deal_Year_1__c = newLumpSum;
        record.New_Deal_Year_2__c = (term >= 2? ongoingLumpSum:0);
        record.New_Deal_Year_3__c = (term >= 3? ongoingLumpSum:0);
        record.New_Deal_Year_4__c = (term == 5? ongoingLumpSum:0);
        record.New_Deal_Year_5__c = (term == 5? ongoingLumpSum:0);
        customerDiscountList.add(record);
        return record;        
    }
	
    public static Detail_P_L_Projection__c calculateTotalCustomerDiscount(String name,String proformaId){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        for(Detail_P_L_Projection__c rec:customerDiscountList){
            record.Rolling_12_Annual__c = record.Rolling_12_Annual__c + rec.Rolling_12_Annual__c;
            record.New_Deal_Year_1__c = record.New_Deal_Year_1__c + rec.New_Deal_Year_1__c;
            record.New_Deal_Year_2__c = record.New_Deal_Year_2__c + rec.New_Deal_Year_2__c;
            record.New_Deal_Year_3__c = record.New_Deal_Year_3__c + rec.New_Deal_Year_3__c;
            record.New_Deal_Year_4__c = record.New_Deal_Year_4__c + rec.New_Deal_Year_4__c;
            record.New_Deal_Year_5__c = record.New_Deal_Year_5__c + rec.New_Deal_Year_5__c;
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateCustomerDiscountNPS(String name,String proformaId,Detail_P_L_Projection__c discount, Detail_P_L_Projection__c netSales){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c =  name;        
        if(netSales.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual_Percent__c = (discount.Rolling_12_Annual__c/netSales.Rolling_12_Annual__c)*100;
            record.Rolling_12_Annual__c = (discount.Rolling_12_Annual__c/netSales.Rolling_12_Annual__c)*100;
        } 
        if(netSales.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1_Percent__c =  (discount.New_Deal_Year_1__c / netSales.New_Deal_Year_1__c)*100;
            record.New_Deal_Year_1__c =  (discount.New_Deal_Year_1__c / netSales.New_Deal_Year_1__c)*100;
        }
        if(netSales.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2_Percent__c = (discount.New_Deal_Year_2__c / netSales.New_Deal_Year_2__c)*100;
            record.New_Deal_Year_3__c = (discount.New_Deal_Year_2__c / netSales.New_Deal_Year_2__c)*100;
        }
        if(netSales.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3_Percent__c = (discount.New_Deal_Year_3__c / netSales.New_Deal_Year_3__c)*100;
            record.New_Deal_Year_3__c = (discount.New_Deal_Year_3__c / netSales.New_Deal_Year_3__c)*100;
        }
        if(netSales.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4_Percent__c = (discount.New_Deal_Year_4__c / netSales.New_Deal_Year_4__c)*100;
            record.New_Deal_Year_4__c = (discount.New_Deal_Year_4__c / netSales.New_Deal_Year_4__c)*100;
        }
        if(netSales.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5_Percent__c = (discount.New_Deal_Year_5__c / netSales.New_Deal_Year_5__c)*100;
            record.New_Deal_Year_5__c = (discount.New_Deal_Year_5__c / netSales.New_Deal_Year_5__c)*100;
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateDistFees(String name,String subType,String proformaId,decimal dist,Detail_P_L_Projection__c prevRec){
        Decimal calculateValue = 0;
        if(CalculateProformaDetailPNLController.routeMarket == 'Distributor'){
            calculateValue = 1;
        } else if(CalculateProformaDetailPNLController.routeMarket == 'Distributor and Direct'){
            calculateValue = 0.5;
        }
        Detail_P_L_Projection__c record = initializeDetailRecord(name,subType,proformaId);
        record.Type__c = 'Total Allowances (Trade, Dist Fees, Cash Disc)';
        if(CalculateProformaDetailPNLController.dealType == 'Foodservice' && name.contains('FS')){
            record.Rolling_12_Annual__c = (prevRec.Rolling_12_Annual__c!=null?prevRec.Rolling_12_Annual__c:0) * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_1__c = (prevRec.New_Deal_Year_1__c!=null?prevRec.New_Deal_Year_1__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_2__c = (prevRec.New_Deal_Year_2__c!=null?prevRec.New_Deal_Year_2__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_3__c = (prevRec.New_Deal_Year_3__c!=null?prevRec.New_Deal_Year_3__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_4__c = (prevRec.New_Deal_Year_4__c!=null?prevRec.New_Deal_Year_4__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_5__c = (prevRec.New_Deal_Year_5__c!=null?prevRec.New_Deal_Year_5__c:0)  * (dist!=null? dist:0) * calculateValue;
        } else if(CalculateProformaDetailPNLController.dealType == 'Office Coffee' && name.contains('OCS')){
            record.Rolling_12_Annual__c = (prevRec.Rolling_12_Annual__c!=null?prevRec.Rolling_12_Annual__c:0) * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_1__c = (prevRec.New_Deal_Year_1__c!=null?prevRec.New_Deal_Year_1__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_2__c = (prevRec.New_Deal_Year_2__c!=null?prevRec.New_Deal_Year_2__c:0)  * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_3__c = (prevRec.New_Deal_Year_3__c!=null?prevRec.New_Deal_Year_3__c:0 ) * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_4__c = (prevRec.New_Deal_Year_4__c!=null?prevRec.New_Deal_Year_4__c:0 ) * (dist!=null? dist:0) * calculateValue;
            record.New_Deal_Year_5__c = (prevRec.New_Deal_Year_5__c!=null?prevRec.New_Deal_Year_5__c:0 ) * (dist!=null? dist:0) * calculateValue;
        } else if(name.contains('Discounts')){
            record.Rolling_12_Annual__c =(prevRec.Rolling_12_Annual__c!=null?prevRec.Rolling_12_Annual__c:0) * dist!=null? dist:0;
            record.New_Deal_Year_1__c = (prevRec.New_Deal_Year_1__c!=null?prevRec.New_Deal_Year_1__c:0)  * dist!=null? dist:0;
            record.New_Deal_Year_2__c = (prevRec.New_Deal_Year_2__c!=null?prevRec.New_Deal_Year_2__c:0)  * dist!=null? dist:0;
            record.New_Deal_Year_3__c = (prevRec.New_Deal_Year_3__c!=null?prevRec.New_Deal_Year_3__c:0)  * dist!=null? dist:0;
            record.New_Deal_Year_4__c = (prevRec.New_Deal_Year_4__c!=null?prevRec.New_Deal_Year_4__c:0)  * dist!=null? dist:0;
            record.New_Deal_Year_5__c = (prevRec.New_Deal_Year_5__c!=null?prevRec.New_Deal_Year_5__c:0) * dist!=null? dist:0;
        }
        allowanceList.add(record);
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateTotalAllowances(String name,String proformaId,Detail_P_L_Projection__c recordNetSales){
        Detail_P_L_Projection__c record = initializeDetailRecord(name, null,proformaId);
        
        for(Detail_P_L_Projection__c rec:allowanceList){
            record.Rolling_12_Annual__c = record.Rolling_12_Annual__c + rec.Rolling_12_Annual__c;
            record.New_Deal_Year_1__c = record.New_Deal_Year_1__c + rec.New_Deal_Year_1__c;
            record.New_Deal_Year_2__c = record.New_Deal_Year_2__c + rec.New_Deal_Year_2__c;
            record.New_Deal_Year_3__c = record.New_Deal_Year_3__c + rec.New_Deal_Year_3__c;
            record.New_Deal_Year_4__c = record.New_Deal_Year_4__c + rec.New_Deal_Year_4__c;
            record.New_Deal_Year_5__c = record.New_Deal_Year_5__c + rec.New_Deal_Year_5__c;
        }
        if(!CalculateProformaDetailPNLController.yearToDivisions.isEmpty() 
           && CalculateProformaDetailPNLController.yearToDivisions.get('Net Proceeds of Sales') != null 
           && CalculateProformaDetailPNLController.yearToDivisions.get('Net Net Sales Total') != null){   
        	 
                record.SL_Portforlio_Apr_DF__c  = (CalculateProformaDetailPNLController.yearToDivisions.get('Net Proceeds of Sales') -
            							CalculateProformaDetailPNLController.yearToDivisions.get('Net Net Sales Total'));
            record.SL_Portforlio_Impact__c = (record.SL_Portforlio_Apr_DF__c - record.Rolling_12_Annual__c) + record.New_Deal_Year_1__c;
  
        } else {
            record.SL_Portforlio_Apr_DF__c  = 0 ;  
            record.SL_Portforlio_Impact__c = 0;
        }
             
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateTotalAllowanceNPS(String name,String proformaId,Detail_P_L_Projection__c totalAllowance, Detail_P_L_Projection__c netSales){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        
        if(netSales.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual_Percent__c = (totalAllowance.Rolling_12_Annual__c/netSales.Rolling_12_Annual__c)*100;
            record.Rolling_12_Annual__c = (totalAllowance.Rolling_12_Annual__c/netSales.Rolling_12_Annual__c)*100;
        } 
        if(netSales.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1_Percent__c =  (totalAllowance.New_Deal_Year_1__c / netSales.New_Deal_Year_1__c)*100;
            record.New_Deal_Year_1__c =  (totalAllowance.New_Deal_Year_1__c / netSales.New_Deal_Year_1__c)*100;
        }
        if(netSales.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2_Percent__c = (totalAllowance.New_Deal_Year_2__c / netSales.New_Deal_Year_2__c)*100;
            record.New_Deal_Year_2__c = (totalAllowance.New_Deal_Year_2__c / netSales.New_Deal_Year_2__c)*100;
        }
        if(netSales.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3_Percent__c = (totalAllowance.New_Deal_Year_3__c / netSales.New_Deal_Year_3__c)*100;
            record.New_Deal_Year_3__c = (totalAllowance.New_Deal_Year_3__c / netSales.New_Deal_Year_3__c)*100;
        }
        if(netSales.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4_Percent__c = (totalAllowance.New_Deal_Year_4__c / netSales.New_Deal_Year_4__c)*100;
            record.New_Deal_Year_4__c = (totalAllowance.New_Deal_Year_4__c / netSales.New_Deal_Year_4__c)*100;
        }
        if(netSales.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5_Percent__c = (totalAllowance.New_Deal_Year_5__c / netSales.New_Deal_Year_5__c)*100;
            record.New_Deal_Year_5__c = (totalAllowance.New_Deal_Year_5__c / netSales.New_Deal_Year_5__c)*100;
        }
        
        if(!CalculateProformaDetailPNLController.yearToDivisions.isEmpty() 
           && CalculateProformaDetailPNLController.yearToDivisions.get('Net Proceeds of Sales') != null           
           && CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Apr_DF__c != 0
           && CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Apr_DF__c != null){   
        	
           record.SL_Portforlio_Apr_DF__c  = ((CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Apr_DF__c
                				/CalculateProformaDetailPNLController.yearToDivisions.get('Net Proceeds of Sales')) * 100).setScale(1);
           }  else {
            record.SL_Portforlio_Apr_DF__c  = 0 ;
        } 
        if(CalculateProformaDetailPNLController.recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Impact__c != null && 
           CalculateProformaDetailPNLController.recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Impact__c != 0 &&
           CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Impact__c != null &&
           CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Impact__c != 0 ){
            record.SL_Portforlio_Impact__c = ((CalculateProformaDetailPNLController.recordToProcessMap.get('Total Allowances (Trade, Dist Fees, Cash Disc)').SL_Portforlio_Impact__c
                                              /CalculateProformaDetailPNLController.recordToProcessMap.get('Net Proceeds of Sales').SL_Portforlio_Impact__c) * 100).setScale(1) ;
  
        } else {
            record.SL_Portforlio_Impact__c = 0;
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateNNSTotal(String name,String proformaId,Detail_P_L_Projection__c total, Detail_P_L_Projection__c netSales){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        if(netSales.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual__c = netSales.Rolling_12_Annual__c-total.Rolling_12_Annual__c;
        } 
        if(netSales.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1__c =  netSales.New_Deal_Year_1__c - total.New_Deal_Year_1__c;
        }
        if(netSales.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2__c = netSales.New_Deal_Year_2__c - total.New_Deal_Year_2__c;
        }
        if(netSales.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3__c = netSales.New_Deal_Year_3__c - total.New_Deal_Year_3__c;
        }
        if(netSales.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4__c = netSales.New_Deal_Year_4__c - total.New_Deal_Year_4__c;
        }
        if(netSales.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5__c = netSales.New_Deal_Year_5__c - total.New_Deal_Year_5__c;
        }
        
        if(!CalculateProformaDetailPNLController.yearToDivisions.isEmpty() 
           && CalculateProformaDetailPNLController.yearToDivisions.get(name) != null){   
                          record.SL_Portforlio_Apr_DF__c = CalculateProformaDetailPNLController.yearToDivisions.get(name);
            record.SL_Portforlio_Impact__c = (record.SL_Portforlio_Apr_DF__c -  record.Rolling_12_Annual__c) 
            							+ record.New_Deal_Year_1__c;
        } else {
			record.SL_Portforlio_Apr_DF__c  = 0 ;   
        	record.SL_Portforlio_Impact__c  = 0 ;   
        }
        
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateNNSNotApplicableToRoyality(String name, String proformaId,String rebateMeasure,Map<String,Detail_P_L_Projection__c> processedRecords){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        Detail_P_L_Projection__c sbcCoffeePounds = processedRecords.get('SBC Coffee Pounds');
        Detail_P_L_Projection__c totalPounds = processedRecords.get('Total Coffee Pounds');
        
        Detail_P_L_Projection__c salesSbc = processedRecords.get('SBC');
        Detail_P_L_Projection__c salesSbcKcup = processedRecords.get('SBC KCUP');          
        Detail_P_L_Projection__c salesEquip = processedRecords.get('EQUIPMENT');
		Detail_P_L_Projection__c npsWithEquipement = processedRecords.get('NPS Excl Equipment');
       
        Detail_P_L_Projection__c sbcDiscount = processedRecords.get('SBC % Off Discount');
        Detail_P_L_Projection__c sbcRebate = processedRecords.get('SBC Coffee Volume Rebates');            
        Detail_P_L_Projection__c nonCoffeeRebate = processedRecords.get('Non-Coffee Rebates');
		Detail_P_L_Projection__c contractNPS = processedRecords.get('Contract Marketing % of NPS');
		Detail_P_L_Projection__c contractRNG = processedRecords.get('Contract Marketing $ per R&G Lb');
		Detail_P_L_Projection__c contractLumpSum = processedRecords.get('Contract Marketing Support (Lump Sum)');
		Detail_P_L_Projection__c equipRNG = processedRecords.get('Equipment Allowance $ per R&G Lb');
		Detail_P_L_Projection__c equipLumpsum = processedRecords.get('Equipment Allowance (Lump Sum)');		
		Detail_P_L_Projection__c tieredrebate = processedRecords.get('Tiered Rebate');
		Detail_P_L_Projection__c growthrebate = processedRecords.get('Growth Rebate');

		Detail_P_L_Projection__c distFSSBC = processedRecords.get('Dist Fees FS Coffee (SBC)');
		Detail_P_L_Projection__c distOCSSBC = processedRecords.get('Dist Fees OCS Coffee (SBC)');		
		Detail_P_L_Projection__c distFSKCUP = processedRecords.get('Dist Fees FS SBUX KCUP');
		Detail_P_L_Projection__c distOCSKCUP = processedRecords.get('Dist Fees OCS SBUX KCUP');
        
        record.Rolling_12_Annual__c = ( salesSbc.Rolling_12_Annual__c - ( sbcDiscount.Rolling_12_Annual__c + sbcRebate.Rolling_12_Annual__c + 
              ((npsWithEquipement.Rolling_12_Annual__c!=0?salesSbc.Rolling_12_Annual__c / npsWithEquipement.Rolling_12_Annual__c:0) * (contractNPS.Rolling_12_Annual__c + contractLumpSum.Rolling_12_Annual__c ))
            + ( rebateMeasure == 'Coffee LBS'? ((totalPounds.Rolling_12_Annual__c!=0?sbcCoffeePounds.Rolling_12_Annual__c / totalPounds.Rolling_12_Annual__c:0) * (tieredrebate.Rolling_12_Annual__c 
            + growthrebate.Rolling_12_Annual__c)) :((npsWithEquipement.Rolling_12_Annual__c!=0?salesSbc.Rolling_12_Annual__c / npsWithEquipement.Rolling_12_Annual__c:0) * (tieredrebate.Rolling_12_Annual__c 
            + growthrebate.Rolling_12_Annual__c  ))) + distFSSBC.Rolling_12_Annual__c + distOCSSBC.Rolling_12_Annual__c + (salesSbc.Rolling_12_Annual__c * 0.01 )) + (salesEquip.Rolling_12_Annual__c - (salesEquip.Rolling_12_Annual__c * 0.01)));
    	system.debug('totalPounds'+totalPounds);
        system.debug('sbcCoffeePounds'+sbcCoffeePounds);
		record.New_Deal_Year_1__c = (salesSbc.New_Deal_Year_1__c - (sbcDiscount.New_Deal_Year_1__c + sbcRebate.New_Deal_Year_1__c + 
             ((npsWithEquipement.New_Deal_Year_1__c!=0?salesSbc.New_Deal_Year_1__c / npsWithEquipement.New_Deal_Year_1__c:0)
              * (contractNPS.New_Deal_Year_1__c + contractLumpSum.New_Deal_Year_1__c + equipLumpsum.New_Deal_Year_1__c)) 
              + ((totalPounds.New_Deal_Year_1__c!=0?sbcCoffeePounds.New_Deal_Year_1__c / totalPounds.New_Deal_Year_1__c:0) 
             * ( contractRNG.New_Deal_Year_1__c + equipRNG.New_Deal_Year_1__c )))) + (rebateMeasure == 'Coffee LBS'? 
                 ((totalPounds.New_Deal_Year_1__c!=0?sbcCoffeePounds.New_Deal_Year_1__c / totalPounds.New_Deal_Year_1__c:0) 
                * (tieredrebate.New_Deal_Year_1__c + growthrebate.New_Deal_Year_1__c)) 
            	: ((npsWithEquipement.New_Deal_Year_1__c!=0?salesSbc.New_Deal_Year_1__c / npsWithEquipement.New_Deal_Year_1__c:0) 
                * (tieredrebate.New_Deal_Year_1__c + growthrebate.New_Deal_Year_1__c))) + distFSSBC.New_Deal_Year_1__c + distOCSSBC.New_Deal_Year_1__c 
             + (salesSbc.New_Deal_Year_1__c * 0.01 ) + (salesSbcKcup.New_Deal_Year_1__c - (nonCoffeeRebate.New_Deal_Year_1__c 
             + ((npsWithEquipement.New_Deal_Year_1__c!=0?salesSbcKcup.New_Deal_Year_1__c / npsWithEquipement.New_Deal_Year_1__c:0) 
             * (contractNPS.New_Deal_Year_1__c + contractLumpSum.New_Deal_Year_1__c + equipLumpsum.New_Deal_Year_1__c)) 
      		 + ((npsWithEquipement.New_Deal_Year_1__c!=0?salesSbcKcup.New_Deal_Year_1__c / npsWithEquipement.New_Deal_Year_1__c:0) * (tieredrebate.New_Deal_Year_1__c 
             + growthrebate.New_Deal_Year_1__c )) + distFSKCUP.New_Deal_Year_1__c + distOCSKCUP.New_Deal_Year_1__c + (salesSbcKcup.New_Deal_Year_1__c * 0.01))) 
             + (salesEquip.New_Deal_Year_1__c - (salesEquip.New_Deal_Year_1__c * 0.01));
		
        record.New_Deal_Year_2__c = salesSbc.New_Deal_Year_2__c - ( sbcDiscount.New_Deal_Year_2__c + sbcRebate.New_Deal_Year_2__c + 
                                                                   ((npsWithEquipement.New_Deal_Year_2__c!=0?salesSbc.New_Deal_Year_2__c / npsWithEquipement.New_Deal_Year_2__c:0) * 
                                                                    (contractNPS.New_Deal_Year_2__c + contractLumpSum.New_Deal_Year_2__c + equipLumpsum.New_Deal_Year_2__c )) 
                                                                   + ((totalPounds.New_Deal_Year_2__c!=0?sbcCoffeePounds.New_Deal_Year_2__c / totalPounds.New_Deal_Year_2__c:0) * 
                                                                      ( contractRNG.New_Deal_Year_2__c + equipRNG.New_Deal_Year_2__c )) + 
                                                                   (rebateMeasure == 'Coffee LBS'? ((totalPounds.New_Deal_Year_2__c!=0?sbcCoffeePounds.New_Deal_Year_2__c / totalPounds.New_Deal_Year_2__c:0) * 
                                                                   (tieredrebate.New_Deal_Year_2__c + growthrebate.New_Deal_Year_2__c)) 
                                                                     : ((npsWithEquipement.New_Deal_Year_2__c!=0?salesSbc.New_Deal_Year_2__c / npsWithEquipement.New_Deal_Year_2__c:0) * (tieredrebate.New_Deal_Year_2__c 
                                                                   + growthrebate.New_Deal_Year_2__c  )) + distFSSBC.New_Deal_Year_2__c + distOCSSBC.New_Deal_Year_2__c + 
                                                                    (salesSbc.New_Deal_Year_2__c * 0.01 ))) + (salesEquip.New_Deal_Year_2__c - (salesEquip.New_Deal_Year_2__c * 0.01));
        
        record.New_Deal_Year_3__c = salesSbc.New_Deal_Year_3__c - ( sbcDiscount.New_Deal_Year_3__c + sbcRebate.New_Deal_Year_3__c + 
                                                                   ((npsWithEquipement.New_Deal_Year_3__c!=0?salesSbc.New_Deal_Year_3__c / npsWithEquipement.New_Deal_Year_3__c:0) * 
                                                                    (contractNPS.New_Deal_Year_3__c + contractLumpSum.New_Deal_Year_3__c + equipLumpsum.New_Deal_Year_3__c )) 
                                                                   + ((totalPounds.New_Deal_Year_3__c!=0?sbcCoffeePounds.New_Deal_Year_3__c / totalPounds.New_Deal_Year_3__c:0) * 
                                                                      ( contractRNG.New_Deal_Year_3__c + equipRNG.New_Deal_Year_3__c )) + 
                                                                   (rebateMeasure == 'Coffee LBS'? ((totalPounds.New_Deal_Year_3__c!=0?sbcCoffeePounds.New_Deal_Year_3__c / totalPounds.New_Deal_Year_3__c:0) * 
                                                                   (tieredrebate.New_Deal_Year_3__c + growthrebate.New_Deal_Year_3__c)) 
                                                                     : ((npsWithEquipement.New_Deal_Year_3__c!=0?salesSbc.New_Deal_Year_3__c / npsWithEquipement.New_Deal_Year_3__c:0) * (tieredrebate.New_Deal_Year_3__c 
                                                                   + growthrebate.New_Deal_Year_3__c  )) + distFSSBC.New_Deal_Year_3__c + distOCSSBC.New_Deal_Year_3__c + 
                                                                    (salesSbc.New_Deal_Year_3__c * 0.01 ))) + (salesEquip.New_Deal_Year_3__c - (salesEquip.New_Deal_Year_3__c * 0.01));
        
        record.New_Deal_Year_4__c = salesSbc.New_Deal_Year_4__c - ( sbcDiscount.New_Deal_Year_4__c + sbcRebate.New_Deal_Year_4__c + 
                                                                   ((npsWithEquipement.New_Deal_Year_4__c!=0?salesSbc.New_Deal_Year_4__c / npsWithEquipement.New_Deal_Year_4__c:0) * 
                                                                    (contractNPS.New_Deal_Year_4__c + contractLumpSum.New_Deal_Year_4__c + equipLumpsum.New_Deal_Year_4__c )) 
                                                                   + ((totalPounds.New_Deal_Year_4__c!=0?sbcCoffeePounds.New_Deal_Year_4__c / totalPounds.New_Deal_Year_4__c:0) * 
                                                                      ( contractRNG.New_Deal_Year_4__c + equipRNG.New_Deal_Year_4__c )) + 
                                                                   (rebateMeasure == 'Coffee LBS'? ((totalPounds.New_Deal_Year_4__c!=0?sbcCoffeePounds.New_Deal_Year_4__c / totalPounds.New_Deal_Year_4__c:0) * 
                                                                   (tieredrebate.New_Deal_Year_4__c + growthrebate.New_Deal_Year_4__c)) 
                                                                     : ((npsWithEquipement.New_Deal_Year_4__c!=0?salesSbc.New_Deal_Year_4__c / npsWithEquipement.New_Deal_Year_4__c:0) * (tieredrebate.New_Deal_Year_4__c 
                                                                   + growthrebate.New_Deal_Year_4__c  )) + distFSSBC.New_Deal_Year_4__c + distOCSSBC.New_Deal_Year_4__c + 
                                                                    (salesSbc.New_Deal_Year_4__c * 0.01 ))) + (salesEquip.New_Deal_Year_4__c - (salesEquip.New_Deal_Year_4__c * 0.01));
        
        record.New_Deal_Year_5__c = salesSbc.New_Deal_Year_5__c - ( sbcDiscount.New_Deal_Year_5__c + sbcRebate.New_Deal_Year_5__c + 
                                                                   ((npsWithEquipement.New_Deal_Year_5__c!= 0?salesSbc.New_Deal_Year_5__c / npsWithEquipement.New_Deal_Year_5__c:0) * 
                                                                    (contractNPS.New_Deal_Year_5__c + contractLumpSum.New_Deal_Year_5__c + equipLumpsum.New_Deal_Year_5__c )) 
                                                                   + ((totalPounds.New_Deal_Year_5__c!=0?sbcCoffeePounds.New_Deal_Year_5__c / totalPounds.New_Deal_Year_5__c:0) * 
                                                                      ( contractRNG.New_Deal_Year_5__c + equipRNG.New_Deal_Year_5__c )) + 
                                                                   (rebateMeasure == 'Coffee LBS'? ((totalPounds.New_Deal_Year_5__c!=0?sbcCoffeePounds.New_Deal_Year_5__c / totalPounds.New_Deal_Year_5__c:0) * 
                                                                   (tieredrebate.New_Deal_Year_5__c + growthrebate.New_Deal_Year_5__c)) 
                                                                     : ((npsWithEquipement.New_Deal_Year_5__c!=0?salesSbc.New_Deal_Year_5__c / npsWithEquipement.New_Deal_Year_5__c:0) * (tieredrebate.New_Deal_Year_5__c 
                                                                   + growthrebate.New_Deal_Year_5__c  )) + distFSSBC.New_Deal_Year_5__c + distOCSSBC.New_Deal_Year_5__c + 
                                                                    (salesSbc.New_Deal_Year_5__c * 0.01 ))) + (salesEquip.New_Deal_Year_5__c - (salesEquip.New_Deal_Year_5__c * 0.01));
        
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateVariableExpense(String name,String subtype,String proformaId,decimal cogsRate,Detail_P_L_Projection__c recordNetSales){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,subtype,proformaId);
        if(subtype==null){
            record.Type__c = name;
        }
        record.Rolling_12_Annual__c = recordNetSales.Rolling_12_Annual__c * (cogsRate!=null? cogsRate/100:0);
        record.New_Deal_Year_1__c = recordNetSales.New_Deal_Year_1__c * (cogsRate!=null? cogsRate/100:0);
        if(name != 'Equipment (sold)'){
            record.New_Deal_Year_2__c = recordNetSales.New_Deal_Year_2__c * (cogsRate!=null? cogsRate/100:0);
            record.New_Deal_Year_3__c = recordNetSales.New_Deal_Year_3__c * (cogsRate!=null? cogsRate/100:0);
            record.New_Deal_Year_4__c = recordNetSales.New_Deal_Year_4__c * (cogsRate!=null? cogsRate/100:0);
            record.New_Deal_Year_5__c = recordNetSales.New_Deal_Year_5__c * (cogsRate!=null? cogsRate/100:0);
        }
        cogsProductList.add(record);
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateBrewVariableExpense(String name,String subtype,String proformaId,decimal cogsRate,decimal newEstmate,decimal annualRev,Revenue_Growth__c revGrowthRec){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,subtype,proformaId);
        if(subtype==null){
            record.Type__c = name;
        }
        Decimal value = (cogsRate!=null? cogsRate/100:0);
        record.Rolling_12_Annual__c = (annualRev!=null?annualRev:0) * value;
        record.New_Deal_Year_1__c = (newEstmate!=null?newEstmate:0) * value;
        if(CalculateProformaDetailPNLController.dealTerm >=2){
        record.New_Deal_Year_2__c = ((newEstmate!=null?newEstmate:0)  * (1 + revGrowthRec.Yr_2_Growth_over_Yr_1__c/100)) * value;
        }
        if(CalculateProformaDetailPNLController.dealTerm >=3){
        record.New_Deal_Year_3__c = ((newEstmate!=null?newEstmate:0)  * (1 + revGrowthRec.Yr_2_Growth_over_Yr_1__c/100 + revGrowthRec.Yr_3_Growth_over_Yr_2__c/100)) * value;
        }
        if(CalculateProformaDetailPNLController.dealTerm ==5){
        record.New_Deal_Year_4__c = ((newEstmate!=null?newEstmate:0)  * (1 + revGrowthRec.Yr_4_Growth_over_Yr_3__c/100 + revGrowthRec.Yr_2_Growth_over_Yr_1__c/100 + revGrowthRec.Yr_3_Growth_over_Yr_2__c/100)) * value;
        }
        if(CalculateProformaDetailPNLController.dealTerm ==5){
        record.New_Deal_Year_5__c = ((newEstmate!=null?newEstmate:0)  * (1 + revGrowthRec.Yr_5_Growth_over_Yr_4__c/100 + revGrowthRec.Yr_4_Growth_over_Yr_3__c/100 + revGrowthRec.Yr_2_Growth_over_Yr_1__c/100 + revGrowthRec.Yr_3_Growth_over_Yr_2__c/100)) * value;
        }
        cogsProductList.add(record);
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateTotalCOGS(String name,String proformaId){
        Detail_P_L_Projection__c record = initializeDetailRecord(name, null,proformaId);
        for(Detail_P_L_Projection__c rec:cogsProductList){
            record.Rolling_12_Annual__c = record.Rolling_12_Annual__c + rec.Rolling_12_Annual__c;
            record.New_Deal_Year_1__c = record.New_Deal_Year_1__c + rec.New_Deal_Year_1__c;
            record.New_Deal_Year_2__c = record.New_Deal_Year_2__c + rec.New_Deal_Year_2__c;
            record.New_Deal_Year_3__c = record.New_Deal_Year_3__c + rec.New_Deal_Year_3__c;
            record.New_Deal_Year_4__c = record.New_Deal_Year_4__c + rec.New_Deal_Year_4__c;
            record.New_Deal_Year_5__c = record.New_Deal_Year_5__c + rec.New_Deal_Year_5__c;
        }
        
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateSBUXRoyality(String name, String proformaId, decimal cogsRate, Detail_P_L_Projection__c recordNetSales, Detail_P_L_Projection__c nonRoyalityNPS){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        Decimal value = (cogsRate!=null? cogsRate/100:0);
        record.Rolling_12_Annual__c = (recordNetSales.Rolling_12_Annual__c - nonRoyalityNPS.Rolling_12_Annual__c) * value;
        record.New_Deal_Year_1__c = (recordNetSales.New_Deal_Year_1__c - nonRoyalityNPS.New_Deal_Year_1__c) * value;
        record.New_Deal_Year_2__c = (recordNetSales.New_Deal_Year_2__c - nonRoyalityNPS.New_Deal_Year_2__c) * value;
        record.New_Deal_Year_3__c = (recordNetSales.New_Deal_Year_3__c - nonRoyalityNPS.New_Deal_Year_3__c) * value;
        record.New_Deal_Year_4__c = (recordNetSales.New_Deal_Year_4__c - nonRoyalityNPS.New_Deal_Year_4__c) * value;
        record.New_Deal_Year_5__c = (recordNetSales.New_Deal_Year_5__c - nonRoyalityNPS.New_Deal_Year_5__c) * value;
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateMarginalContribution(String name, String proformaId, Map<string,Detail_P_L_Projection__c> recordMap){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        Detail_P_L_Projection__c recordNNS = recordMap.get('Net Net Sales Total');        
        Detail_P_L_Projection__c totalCOGS = recordMap.get('Total Product COGS');        
        Detail_P_L_Projection__c vdeRecord = recordMap.get('Variable Distribution Expense');        
        Detail_P_L_Projection__c thirdRoyality = recordMap.get('Third Party Royalty (SBUX Royalty)');
        
        record.Rolling_12_Annual__c = (recordNNS.Rolling_12_Annual__c - totalCOGS.Rolling_12_Annual__c 
                                       - vdeRecord.Rolling_12_Annual__c - thirdRoyality.Rolling_12_Annual__c);
        record.New_Deal_Year_1__c = (recordNNS.New_Deal_Year_1__c - totalCOGS.New_Deal_Year_1__c 
                                       - vdeRecord.New_Deal_Year_1__c - thirdRoyality.New_Deal_Year_1__c);
        record.New_Deal_Year_2__c = (recordNNS.New_Deal_Year_2__c - totalCOGS.New_Deal_Year_2__c 
                                       - vdeRecord.New_Deal_Year_2__c - thirdRoyality.New_Deal_Year_2__c);
        record.New_Deal_Year_3__c = (recordNNS.New_Deal_Year_3__c - totalCOGS.New_Deal_Year_3__c 
                                       - vdeRecord.New_Deal_Year_3__c - thirdRoyality.New_Deal_Year_3__c);
        record.New_Deal_Year_4__c = (recordNNS.New_Deal_Year_4__c - totalCOGS.New_Deal_Year_4__c 
                                       - vdeRecord.New_Deal_Year_4__c - thirdRoyality.New_Deal_Year_4__c);
        record.New_Deal_Year_5__c = (recordNNS.New_Deal_Year_5__c - totalCOGS.New_Deal_Year_5__c 
                                       - vdeRecord.New_Deal_Year_5__c - thirdRoyality.New_Deal_Year_5__c);
       
        if(!CalculateProformaDetailPNLController.yearToDivisions.isEmpty() 
           && CalculateProformaDetailPNLController.yearToDivisions.get(name) != null){   
                          record.SL_Portforlio_Apr_DF__c = CalculateProformaDetailPNLController.yearToDivisions.get(name);
            record.SL_Portforlio_Impact__c = (record.SL_Portforlio_Apr_DF__c -  record.Rolling_12_Annual__c) 
            							+ record.New_Deal_Year_1__c;
        } else {
			record.SL_Portforlio_Apr_DF__c  = 0 ;   
        	record.SL_Portforlio_Impact__c  = 0 ;   
        }
       
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateMarginalContributionPercent(String name,String proformaId,Detail_P_L_Projection__c marginalCont, Detail_P_L_Projection__c nnsRecord){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        
        if(nnsRecord.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual_Percent__c = (marginalCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;            
            record.Rolling_12_Annual__c = (marginalCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;
        } 
        if(nnsRecord.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1_Percent__c =  (marginalCont.New_Deal_Year_1__c / nnsRecord.New_Deal_Year_1__c)*100;            
            record.New_Deal_Year_1__c =  (marginalCont.New_Deal_Year_1__c / nnsRecord.New_Deal_Year_1__c)*100;
        }
        if(nnsRecord.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2_Percent__c = (marginalCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;            
            record.New_Deal_Year_2__c = (marginalCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;
        }
        if(nnsRecord.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3_Percent__c = (marginalCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;            
            record.New_Deal_Year_3__c = (marginalCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;
        }
        if(nnsRecord.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4_Percent__c = (marginalCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;            
            record.New_Deal_Year_4__c = (marginalCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;
        }
        if(nnsRecord.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5_Percent__c = (marginalCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;            
            record.New_Deal_Year_5__c = (marginalCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;
        }
        if(!CalculateProformaDetailPNLController.yearToDivisions.isEmpty() 
           && CalculateProformaDetailPNLController.yearToDivisions.get('Marginal Contribution') != null
          && CalculateProformaDetailPNLController.yearToDivisions.get('Net Net Sales Total') != null
          && CalculateProformaDetailPNLController.yearToDivisions.get('Marginal Contribution') != 0
          && CalculateProformaDetailPNLController.yearToDivisions.get('Net Net Sales Total') != 0){   
            record.SL_Portforlio_Apr_DF__c = ((CalculateProformaDetailPNLController.yearToDivisions.get('Marginal Contribution')/
                CalculateProformaDetailPNLController.yearToDivisions.get('Net Net Sales Total'))*100).setScale(1);
          } else {
			record.SL_Portforlio_Apr_DF__c  = 0 ;   
          }
        
        if(
           CalculateProformaDetailPNLController.recordToProcessMap.get('Marginal Contribution').SL_Portforlio_Impact__c != null
          && CalculateProformaDetailPNLController.recordToProcessMap.get('Net Net Sales Total').SL_Portforlio_Impact__c != null
         && CalculateProformaDetailPNLController.recordToProcessMap.get('Marginal Contribution').SL_Portforlio_Impact__c != 0
          && CalculateProformaDetailPNLController.recordToProcessMap.get('Net Net Sales Total').SL_Portforlio_Impact__c != 0){
           record.SL_Portforlio_Impact__c = ((CalculateProformaDetailPNLController.recordToProcessMap.get('Marginal Contribution').SL_Portforlio_Impact__c/
                                             CalculateProformaDetailPNLController.recordToProcessMap.get('Net Net Sales Total').SL_Portforlio_Impact__c)*100).setScale(1);
        } else { 
        	record.SL_Portforlio_Impact__c  = 0 ;   
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateFixedExpense(String name,String proformaId,decimal fixedRate,Detail_P_L_Projection__c recordNNS){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);       
        record.Type__c = name;
        record.Rolling_12_Annual__c = recordNNS.Rolling_12_Annual__c * (fixedRate!=null? fixedRate/100:0);
        record.New_Deal_Year_1__c = recordNNS.New_Deal_Year_1__c * (fixedRate!=null? fixedRate/100:0);
        record.New_Deal_Year_2__c = recordNNS.New_Deal_Year_2__c * (fixedRate!=null? fixedRate/100:0);
        record.New_Deal_Year_3__c = recordNNS.New_Deal_Year_3__c * (fixedRate!=null? fixedRate/100:0);
        record.New_Deal_Year_4__c = recordNNS.New_Deal_Year_4__c * (fixedRate!=null? fixedRate/100:0);
        record.New_Deal_Year_5__c = recordNNS.New_Deal_Year_5__c * (fixedRate!=null? fixedRate/100:0);
        if(name.contains('Trade')){
            cogsProductList.add(record);
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateFixedExpenseDepre(String name,String proformaId,Integer dealTerm,map<String,Id> dealMap){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);       
        record.Type__c = name;
        //system.debug('getLoanEqupRecords--'+getLoanEqupRecords);
        Loaned_Equipment_Investment__c newloanRec = getLoanEqupRecords(dealMap.get('New Deal')) !=null ?
            									getLoanEqupRecords(dealMap.get('New Deal'))[0]: null;
        if(dealMap.get('Existing Deal') != null) {
            Loaned_Equipment_Investment__c exloanRec = getLoanEqupRecords(dealMap.get('Existing Deal'))[0];
        record.Rolling_12_Annual__c = (exloanRec!=null?exloanRec.Existing_Deal_Annual_Depreciation__c:0);
        }
        if(newloanRec != null ){
            record.New_Deal_Year_1__c = newloanRec.Annual_Depreciation_SBUX_SBC_Year_1__c;
            if(dealTerm >= 2){
                record.New_Deal_Year_2__c = newloanRec.Annual_Depreciation_SBUX_SBC_Year_2__c;
            }  
            if(dealTerm >= 3){
                record.New_Deal_Year_3__c = newloanRec.Annual_Depreciation_SBUX_SBC_Year_3__c;
            }  
            if(dealTerm == 5){
                record.New_Deal_Year_4__c = newloanRec.Annual_Depreciation_SBUX_SBC_Year_4__c;
            }  
            if(dealTerm == 5){
                record.New_Deal_Year_5__c = newloanRec.Annual_Depreciation_SBUX_SBC_Year_5__c;
            }
        }
            
        return record;        
    }
    public static Detail_P_L_Projection__c calculateTotalFixedExpense(String name,String proformaId,Map<String,Detail_P_L_Projection__c> recordToProcessMap){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);       
        record.Type__c = name;
        Detail_P_L_Projection__c tradeDeprec = recordToProcessMap.get('Trade Asset Expense (Depreciation) SBUX/SBC');
		Detail_P_L_Projection__c tradeFreight = recordToProcessMap.get('Trade Asset Expense (Freight)');
        Detail_P_L_Projection__c tradeRNM = recordToProcessMap.get('Trade Asset Expense (R&M)');
        Integer dealTerm = CalculateProformaDetailPNLController.dealTerm;
        
        record.Rolling_12_Annual__c = tradeDeprec.Rolling_12_Annual__c + tradeFreight.Rolling_12_Annual__c + tradeRNM.Rolling_12_Annual__c;
        record.New_Deal_Year_1__c = tradeDeprec.New_Deal_Year_1__c + tradeFreight.New_Deal_Year_1__c + tradeRNM.New_Deal_Year_1__c;
        if(dealTerm>=2){
            record.New_Deal_Year_2__c = tradeDeprec.New_Deal_Year_2__c + tradeFreight.New_Deal_Year_2__c + tradeRNM.New_Deal_Year_2__c;
        }
        if(dealTerm>=3){
            record.New_Deal_Year_3__c = tradeDeprec.New_Deal_Year_3__c + tradeFreight.New_Deal_Year_3__c + tradeRNM.New_Deal_Year_3__c;
        }
        if(dealTerm==5){
            record.New_Deal_Year_4__c = tradeDeprec.New_Deal_Year_4__c + tradeFreight.New_Deal_Year_4__c + tradeRNM.New_Deal_Year_4__c;
        }
        if(dealTerm==5){
            record.New_Deal_Year_5__c = tradeDeprec.New_Deal_Year_5__c + tradeFreight.New_Deal_Year_5__c + tradeRNM.New_Deal_Year_5__c;  
        }
            
        return record;        
    }
    
    public static Detail_P_L_Projection__c calculateCustomerCont(String name, String proformaId, Map<string,Detail_P_L_Projection__c> recordMap){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        Detail_P_L_Projection__c marginalCon = recordMap.get('Marginal Contribution');        
        Detail_P_L_Projection__c pfmeRec = recordMap.get('PFME (Marketing A&P)');        
        Detail_P_L_Projection__c tradeTotal = recordMap.get('Trade Asset Expense Total');        
        Detail_P_L_Projection__c opfeRec = recordMap.get('OPFE/BG');
        
        record.Rolling_12_Annual__c = (marginalCon.Rolling_12_Annual__c - pfmeRec.Rolling_12_Annual__c 
                                       - tradeTotal.Rolling_12_Annual__c - opfeRec.Rolling_12_Annual__c);
        record.New_Deal_Year_1__c = (marginalCon.New_Deal_Year_1__c - pfmeRec.New_Deal_Year_1__c 
                                       - tradeTotal.New_Deal_Year_1__c - opfeRec.New_Deal_Year_1__c);
        record.New_Deal_Year_2__c = (marginalCon.New_Deal_Year_2__c - pfmeRec.New_Deal_Year_2__c 
                                       - tradeTotal.New_Deal_Year_2__c - opfeRec.New_Deal_Year_2__c);
        record.New_Deal_Year_3__c = (marginalCon.New_Deal_Year_3__c - pfmeRec.New_Deal_Year_3__c 
                                       - tradeTotal.New_Deal_Year_3__c - opfeRec.New_Deal_Year_3__c);
        record.New_Deal_Year_4__c = (marginalCon.New_Deal_Year_4__c - pfmeRec.New_Deal_Year_4__c 
                                       - tradeTotal.New_Deal_Year_4__c - opfeRec.New_Deal_Year_4__c);
        record.New_Deal_Year_5__c = (marginalCon.New_Deal_Year_5__c - pfmeRec.New_Deal_Year_5__c 
                                       - tradeTotal.New_Deal_Year_5__c - opfeRec.New_Deal_Year_5__c);
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateCustomerContTotal(String name,String proformaId,Detail_P_L_Projection__c customerCont, Detail_P_L_Projection__c nnsRecord){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        
        if(nnsRecord.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual_Percent__c = (customerCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;            
            record.Rolling_12_Annual__c = (customerCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;
        } 
        if(nnsRecord.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1_Percent__c = (customerCont.New_Deal_Year_1__c / nnsRecord.New_Deal_Year_1__c)*100;            
            record.New_Deal_Year_1__c = (customerCont.New_Deal_Year_1__c / nnsRecord.New_Deal_Year_1__c)*100;
        }
        if(nnsRecord.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2_Percent__c = (customerCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;            
            record.New_Deal_Year_2__c = (customerCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;
        }
        if(nnsRecord.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3_Percent__c = (customerCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;
            record.New_Deal_Year_3__c = (customerCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;
        }
        if(nnsRecord.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4_Percent__c = (customerCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;
            record.New_Deal_Year_4__c = (customerCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;
        }
        if(nnsRecord.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5_Percent__c = (customerCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;
            record.New_Deal_Year_5__c = (customerCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;
        }
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateOP1(String name, String proformaId, Map<string,Detail_P_L_Projection__c> recordMap){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        Detail_P_L_Projection__c CustomerCon = recordMap.get('Customer Contribution');        
        Detail_P_L_Projection__c fixedRec = recordMap.get('Fixed Distribution Expense');        
        Detail_P_L_Projection__c mogeRec = recordMap.get('MOGE/GLOBE');        
        Detail_P_L_Projection__c otherRec = recordMap.get('Other Fixed Costs');
        
        record.Rolling_12_Annual__c = (CustomerCon.Rolling_12_Annual__c - fixedRec.Rolling_12_Annual__c 
                                       - mogeRec.Rolling_12_Annual__c - otherRec.Rolling_12_Annual__c);
        record.New_Deal_Year_1__c = (CustomerCon.New_Deal_Year_1__c - fixedRec.New_Deal_Year_1__c 
                                       - mogeRec.New_Deal_Year_1__c - otherRec.New_Deal_Year_1__c);
        record.New_Deal_Year_2__c = (CustomerCon.New_Deal_Year_2__c - fixedRec.New_Deal_Year_2__c 
                                       - mogeRec.New_Deal_Year_2__c - otherRec.New_Deal_Year_2__c);
        record.New_Deal_Year_3__c = (CustomerCon.New_Deal_Year_3__c - fixedRec.New_Deal_Year_3__c 
                                       - mogeRec.New_Deal_Year_3__c - otherRec.New_Deal_Year_3__c);
        record.New_Deal_Year_4__c = (CustomerCon.New_Deal_Year_4__c - fixedRec.New_Deal_Year_4__c 
                                       - mogeRec.New_Deal_Year_4__c - otherRec.New_Deal_Year_4__c);
        record.New_Deal_Year_5__c = (CustomerCon.New_Deal_Year_5__c - fixedRec.New_Deal_Year_5__c 
                                       - mogeRec.New_Deal_Year_5__c - otherRec.New_Deal_Year_5__c);
        return record;
    }
    
    public static Detail_P_L_Projection__c calculateOP1NNS(String name,String proformaId,Detail_P_L_Projection__c customerCont, Detail_P_L_Projection__c nnsRecord){
        Detail_P_L_Projection__c record = initializeDetailRecord(name,null,proformaId);
        record.Type__c = name;
        
        if(nnsRecord.Rolling_12_Annual__c != 0){
            record.Rolling_12_Annual_Percent__c = (customerCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;            
            record.Rolling_12_Annual__c = (customerCont.Rolling_12_Annual__c/nnsRecord.Rolling_12_Annual__c)*100;
        } 
        if(nnsRecord.New_Deal_Year_1__c != 0){
            record.New_Deal_Year_1_Percent__c =  (customerCont.New_Deal_Year_1__c / nnsRecord.New_Deal_Year_1__c)*100;
        }
        if(nnsRecord.New_Deal_Year_2__c != 0){
            record.New_Deal_Year_2_Percent__c = (customerCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;
            record.New_Deal_Year_2__c = (customerCont.New_Deal_Year_2__c / nnsRecord.New_Deal_Year_2__c)*100;
        }
        if(nnsRecord.New_Deal_Year_3__c != 0){
            record.New_Deal_Year_3_Percent__c = (customerCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;
            record.New_Deal_Year_3__c = (customerCont.New_Deal_Year_3__c / nnsRecord.New_Deal_Year_3__c)*100;
        }
        if(nnsRecord.New_Deal_Year_4__c != 0){
            record.New_Deal_Year_4_Percent__c = (customerCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;
            record.New_Deal_Year_4__c = (customerCont.New_Deal_Year_4__c / nnsRecord.New_Deal_Year_4__c)*100;
        }
        if(nnsRecord.New_Deal_Year_5__c != 0){
            record.New_Deal_Year_5_Percent__c = (customerCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;
            record.New_Deal_Year_5__c = (customerCont.New_Deal_Year_5__c / nnsRecord.New_Deal_Year_5__c)*100;
        }
        return record;
    }
    
    public static List<Loaned_Equipment_Investment__c> getLoanEqupRecords(Id dealId){
        try {
            List<Loaned_Equipment_Investment__c> loanRec = [select Id,Existing_Deal_Annual_Depreciation__c,                                                            
                                                            Annual_Depreciation_SBUX_SBC_Year_1__c,
                                                            Annual_Depreciation_SBUX_SBC_Year_2__c,
                                                            Annual_Depreciation_SBUX_SBC_Year_3__c,
                                                            Annual_Depreciation_SBUX_SBC_Year_4__c,
                                                            Annual_Depreciation_SBUX_SBC_Year_5__c
                                                           from Loaned_Equipment_Investment__c 
                                                            where Deal__c = :dealId Limit 1];
            return loanRec;
        } catch (Exception e) {throw new AuraHandledException(e.getMessage());}
    }
    
    public static List<Revenue_Growth__c> getRevenueGrowthRecords(String productMix, String dealId){
        try {
            List<Revenue_Growth__c> revenueGrowthList = [select Id, Product_Category__c,Compound_type__c, Annual_Revenue__c, Avg_Weekly_LBS__c,Annual_LBS__c,
                                                         Core__c,Specialty__c,Limited__c,Total__c,Yr_1__c,Weighted_Avg_Listpricing__c,Yr_2_Growth_over_Yr_1__c,
                                                         Yr_3_Growth_over_Yr_2__c,Yr_4_Growth_over_Yr_3__c,Yr_5_Growth_over_Yr_4__c
                                                         from Revenue_Growth__c where Compound_Type__c = :productMix
                                                        And Deal__c = :dealId];
            return revenueGrowthList;
        } catch (Exception e) {throw new AuraHandledException(e.getMessage());}
    }
    
    //END
    public static String getTypebySubType(String subType){
        return subTypeVsType.get(subType);
    }
}