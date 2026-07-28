public without sharing class DealEvalutionMatrixAuraController {
    
    @AuraEnabled
    public static List<wrapperFinacialMetrics> fetchFinancialMetrics(String proformaId)
    {
        List<wrapperFinacialMetrics> fmData = new List<wrapperFinacialMetrics>();
        List<Detail_P_L_Projection__c> detailLst = [SELECT Id, Name, SL_Portforlio_Apr_DF__c,New_Deal_Year_1__c, New_Deal_Year_2__c, New_Deal_Year_3__c, 
                                                    New_Deal_Year_4__c, New_Deal_Year_5__c, Rolling_12_Annual__c, Rolling_12_Annual_Percent__c,
                                                    New_Deal_Year_1_Percent__c, New_Deal_Year_2_Percent__c, New_Deal_Year_3_Percent__c, 
                                                    New_Deal_Year_4_Percent__c, New_Deal_Year_5_Percent__c, Total_Term_Summary__c, 
                                                    Total_Term_Summary_Percent__c, Proforma__c, Type__c, Sub_Type__c,SL_Portforlio_Impact__c 
                                                    FROM Detail_P_L_Projection__c where Proforma__c =:proformaId];
        wrapperFinacialMetrics obj;
        obj = new wrapperFinacialMetrics('NPS');
        system.debug(obj);
        fmData.add(obj);
        obj = new wrapperFinacialMetrics('Total Customer Trade');
        fmData.add(obj);
        obj = new wrapperFinacialMetrics('Total Allowances Rate (Cust Trade + Dist Fees + Cash Discount)');
        fmData.add(obj);
        obj = new wrapperFinacialMetrics('NNS');
        fmData.add(obj);
        obj = new wrapperFinacialMetrics('MC %');
        fmData.add(obj);
        for(wrapperFinacialMetrics itrWrap: fmData){
            if(itrWrap.parameterName == 'NPS'){
                for(Detail_P_L_Projection__c itrDp:detailLst){
                    if(itrDp.Name == 'Net Proceeds of Sales'){
                        itrWrap.year1= itrDp.New_Deal_Year_1__c==null?0:itrDp.New_Deal_Year_1__c;
                        itrWrap.totalTerm=itrDp.Total_Term_Summary__c==null?0:itrDp.Total_Term_Summary__c;
                        itrWrap.exDeal=itrDp.Rolling_12_Annual__c==null?0:itrDp.Rolling_12_Annual__c;
                        itrWrap.portpolio= null;
                    }
                }
            }else if(itrWrap.parameterName == 'Total Customer Trade'){
                
                for(Detail_P_L_Projection__c itrDp:detailLst){
                    if(itrDp.Name == 'Customer Discount % of NPS'){
                        itrWrap.year1= (itrDp.New_Deal_Year_1_Percent__c==null?0:itrDp.New_Deal_Year_1_Percent__c).setScale(1);
                        itrWrap.totalTerm=(itrDp.Total_Term_Summary_Percent__c==null?0:itrDp.Total_Term_Summary_Percent__c).setScale(1);
                        itrWrap.exDeal=(itrDp.Rolling_12_Annual_Percent__c==null?0:itrDp.Rolling_12_Annual_Percent__c).setScale(1);
                        itrWrap.portpolio= null;
                    }
                }
            }else if(itrWrap.parameterName == 'Total Allowances Rate (Cust Trade + Dist Fees + Cash Discount)'){
                for(Detail_P_L_Projection__c itrDp:detailLst){
                    if(itrDp.Name == 'Total Allowances % of NPS'){
                        itrWrap.year1= (itrDp.New_Deal_Year_1_Percent__c==null?0:itrDp.New_Deal_Year_1_Percent__c).setScale(1);
                        itrWrap.totalTerm=(itrDp.Total_Term_Summary_Percent__c==null?0:itrDp.Total_Term_Summary_Percent__c).setScale(1);
                        itrWrap.exDeal=(itrDp.Rolling_12_Annual_Percent__c==null?0:itrDp.Rolling_12_Annual_Percent__c).setScale(1);
                        itrWrap.portpolio= (itrDp.SL_Portforlio_Impact__c==null?0:itrDp.SL_Portforlio_Impact__c).setScale(1);
                    }
                }   
            }else if(itrWrap.parameterName == 'NNS'){
                for(Detail_P_L_Projection__c itrDp:detailLst){
                    if(itrDp.Name == 'Net Net Sales Total'){
                        itrWrap.year1= itrDp.New_Deal_Year_1__c==null?0:itrDp.New_Deal_Year_1__c;
                        itrWrap.totalTerm=itrDp.Total_Term_Summary__c==null?0:itrDp.Total_Term_Summary__c;
                        itrWrap.exDeal=itrDp.Rolling_12_Annual__c==null?0:itrDp.Rolling_12_Annual__c;
                        itrWrap.portpolio= null;
                    }
                } 
            }else{
                 for(Detail_P_L_Projection__c itrDp:detailLst){
                    if(itrDp.Name == 'Marginal Contribution % NNS (40% Target)'){
                         itrWrap.year1= (itrDp.New_Deal_Year_1_Percent__c==null?0:itrDp.New_Deal_Year_1_Percent__c).setScale(1);
                        itrWrap.totalTerm=(itrDp.Total_Term_Summary_Percent__c==null?0:itrDp.Total_Term_Summary_Percent__c).setScale(1);
                        itrWrap.exDeal=(itrDp.Rolling_12_Annual_Percent__c==null?0:itrDp.Rolling_12_Annual_Percent__c).setScale(1);
                        itrWrap.portpolio= (itrDp.SL_Portforlio_Impact__c==null?0:itrDp.SL_Portforlio_Impact__c).setScale(1);
                    }
                }
            }
                        
        }
        return fmData;
        
    }    
    public class wrapperFinacialMetrics{
        @AuraEnabled public string parameterName{get;set;}
        @AuraEnabled public Decimal year1{get;set;}
        @AuraEnabled public Decimal totalTerm{get;set;}
        @AuraEnabled public Decimal exDeal{get;set;}
        @AuraEnabled public Decimal portpolio{get;set;}
        
        public wrapperFinacialMetrics(String pn){
            parameterName = pn;
            year1=0;
            totalTerm=0;
            exDeal=0;
            portpolio=0;
        }
    }
}