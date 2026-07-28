/**
* Class Name: CloneProforma
* Created By:Cognizant
* Requirement/Project Name:Release 6.0.02  NCPSL-20031
* Description:This class is use via screen flow to clone the proforma related records.
*/
public with sharing class CloneProforma {
    @InvocableMethod(label='Clone Proforma' description='Clone Proforma Record' category='Proforma')
    public static void createProforma(List<String> proformaId) {
        try{
            List<CustomNotificationType > TemplateInfoDetail = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName='Proforma_Task_Creation_Complete_and_Reject'];
            Messaging.CustomNotification currNotification = new Messaging.CustomNotification();
            String cloneProformaId = CloneProformaRecord(proformaId);
            System.debug(CloneProformaId);
            String newDealId,exDealId;
            List<Revenue_Calculator__c> revCalList =  CloneRevenueCalRecord(proformaId,cloneProformaId);
            System.debug(revCalList);
            List<Deal__c> dealList = CloneDealRecord(proformaId,cloneProformaId);
            List<Deal__c> olddealId = [SELECT Id From Deal__c where Proforma__c=: proformaId];
            List<String> dealListIds = new List<String>();
            For(Deal__c itrdeal:olddealId){
                dealListIds.add(itrdeal.Id);
            }
            System.debug(dealList);
            List<String> dealId = new List<String>();
            for(Deal__c dealitr:dealList){
                if(dealitr.RecordType.name == 'New Deal'){
                    newDealId = dealitr.Id;
                }else{
                    exDealId = dealitr.Id;
                }
            }
            List<Revenue_Growth__c> revenueGrowthList = CloneRevneueGrowthRecord(proformaId,newDealId,exDealId,dealListIds);
            List<Customer_Trade__c> customerTradeList = CloneCustomerTradeRecord(proformaId,newDealId,exDealId,dealListIds);
            List<Loaned_Equipment_Investment__c> loanEquList = CloneloanEquInvRecord(proformaId,newDealId,exDealId,dealListIds);
            if(exDealId!= null){
                Boolean isUpdate = RevenueGrowthLWCHelper.updateRecords(exDealId);
                List<String> exdealids = new List<string>();
                exdealids.add(exDealId);
                RevenueGrowthLWCHelper.calculateDiscountPercentage(exdealids);
            }
            if(newDealId!= null){
            Boolean isUpdateNew = RevenueGrowthLWCHelper.updateRecords(newDealId);
            List<String> newdealids = new List<string>();
            newdealids.add(newDealId);
            RevenueGrowthLWCHelper.calculateDiscountPercentage(newdealids);
            }
            System.debug(loanEquList);
            List<Proforma__c> newCreatedProforma = [Select Id,Name,OwnerId,LastModifiedById from Proforma__c where Id=:CloneProformaId];
            currNotification.setTitle('Clone operation complete:');
            currNotification.setBody(newCreatedProforma[0].Name+' Created Successfully.');
            currNotification.setNotificationTypeId(TemplateInfoDetail[0].Id);
            currNotification.setTargetId(newCreatedProforma[0].Id);
            Set<String> sendId = new Set<String>();
            SendId.add(newCreatedProforma[0].LastModifiedById);
            currNotification.send(sendId);
        }catch(Exception e)
        {
            system.debug('There is an error in CloneProforma class'+ e);
        }    
    }
    public static List<Revenue_Growth__c> CloneRevneueGrowthRecord(List<String> ProformaId,String newDealId, String exDealId,List<String> dealListIds){
        List<Revenue_Growth__c> revneueGrowthList = [SELECT Id, recordTypeId,deal__c,RecordType.Name,Product_Category__c,Compound_type__c, Annual_Revenue__c, Avg_Weekly_LBS__c,Annual_LBS__c,
                                                     Core__c,Specialty__c,Limited__c,Total__c,Yr_1__c,Yr_2_Growth_over_Yr_1__c,
                                                     Yr_3_Growth_over_Yr_2__c,Yr_4_Growth_over_Yr_3__c,Yr_5_Growth_over_Yr_4__c
                                                     from Revenue_Growth__c where Deal__c=:dealListIds];
        
        List<Revenue_Growth__c> insertrevneueGrowthList = new List<Revenue_Growth__c>();
        if(!revneueGrowthList.isEmpty()){ 
            Revenue_Growth__c revenuegrowthrecord;
            for(Revenue_Growth__c itr:revneueGrowthList){
                revenuegrowthrecord = new Revenue_Growth__c();
                revenuegrowthrecord = itr.clone(false,true,false,false);
                if(revenuegrowthrecord.RecordType.Name =='New Deal Revenue Growth'){
                    revenuegrowthrecord.deal__c=newDealId;
                }else{
                    revenuegrowthrecord.deal__c=exDealId; 
                }
                insertrevneueGrowthList.add(revenuegrowthrecord);
            }
            insert insertrevneueGrowthList;
        }
        return insertrevneueGrowthList;
        
    }
    
    public static List<Customer_Trade__c> CloneCustomerTradeRecord(List<String> ProformaId,String newDealId, String exDealId,List<String> dealListIds){
        List<Customer_Trade__c> customerTradeList = [Select Id,Product_Category__c,RecordTypeId,RecordType.Name,Proposed_Discount_Off_List__c ,Coffee_Volume_Rebate_R_G_Lb__c ,Non_Coffee_Rebate_of_NPS__c ,Contract_Marketing_Support_of_NPS__c,
                                                     Contract_Marketing_Support_R_G_Lb__c, Equipment_Allowance_R_G_Lb__c ,Teavana_Rebate_of_NPS__c ,Rebate_Structure__c , Rebate_Measure__c , Contract_Marketing_Year_1__c , Contract_Marketing_Ongoing_Annual__c,Equipment_Allowance_Year_1__c,
                                                     Equipment_Allowance_Ongoing_Annual__c,Coffee_Growth_Rebate_LB__c , Coffee_Growth_Rebate_of_NPS__c ,Tiered_Rebate_of_NPS__c , Contract_Marketing_Annual_Cost__c,Equipment_Allowance_Annual_Cost__c from Customer_Trade__c where Deal__c=:dealListIds];
        
        List<Customer_Trade__c> insertcustomerTradeList = new List<Customer_Trade__c>();
        if(!customerTradeList.isEmpty()){
            Customer_Trade__c customerTradeRecord;
            for(Customer_Trade__c itr:customerTradeList){
                customerTradeRecord = new Customer_Trade__c();
                customerTradeRecord = itr.clone(false,true,false,false);
                if(customerTradeRecord.RecordType.Name =='New Deal Customer Trade'){
                    customerTradeRecord.deal__c=newDealId;
                }else{
                    customerTradeRecord.deal__c=exDealId; 
                }
                insertcustomerTradeList.add(customerTradeRecord);
            }
            insert insertcustomerTradeList;
        }
        return insertcustomerTradeList;
        
    }
    
    public static List<Loaned_Equipment_Investment__c> CloneloanEquInvRecord(List<String> ProformaId,String newDealId, String exDealId,List<String> dealListIds){
        
        List<Loaned_Equipment_Investment__c> loanedEqList = [SELECT Id,Deal__c,Existing_Deal_Total_Investment__c,RecordTypeId,RecordType.Name,Total_Investment_SBUX_SBC_Year_1__c,Total_Investment_SBUX_SBC_Year_2__c,Total_Investment_SBUX_SBC_Year_3__c,Total_Investment_SBUX_SBC_Year_4__c,Total_Investment_SBUX_SBC_Year_5__c from Loaned_Equipment_Investment__c where Deal__c=:dealListIds];
        
        List<Loaned_Equipment_Investment__c> insertLoanedEqlist = new List<Loaned_Equipment_Investment__c>();
        if(!loanedEqList.isEmpty()){   
            Loaned_Equipment_Investment__c loanedEqrecord;
            for(Loaned_Equipment_Investment__c itr:loanedEqList){
                loanedEqrecord = new Loaned_Equipment_Investment__c();
                loanedEqrecord = itr.clone(false,true,false,false);
                if(loanedEqrecord.RecordType.Name =='New Deal Loaned Equipment Investment'){
                    loanedEqrecord.deal__c=newDealId;
                }else{
                    loanedEqrecord.deal__c=exDealId; 
                }
                insertLoanedEqlist.add(loanedEqrecord);
            }
            insert insertLoanedEqlist;
        }
        return insertLoanedEqlist;
        
    }
    
    public static String CloneProformaRecord(List<String> proformaId){
        List<Proforma__c> proformaList =[Select Customer_Channel__c,Customer_Name__c,Deal_Term__c,Deal_Type__c,Status__c,Route_to_Market__c,Opportunity__c,New_or_Existing_Customer__c,Estimated_Start_Date__c from Proforma__c where Id= :proformaId];
        List<Proforma__c> insertProformaList = new List<Proforma__c>();
        if(!proformaList.isEmpty()){    
            Proforma__c objProforma;
            for(Proforma__c itrProforma:proformaList)
            {
                objProforma=new Proforma__c();
                objProforma =itrProforma.clone(false,true,false,false);
                objProforma.Status__c = 'Draft';
                if(objProforma.Estimated_Start_Date__c <= System.Today()){
                    objProforma.Estimated_Start_Date__c = null;  
                }
                insertProformaList.add(objProforma);
            }
            Insert insertProformaList;
            System.debug(insertProformaList[0].Id);
            return insertProformaList[0].Id;
        }
        return null;
    }
    public static List<Deal__c> CloneDealRecord(List<String> proformaId,String CloneproformaRecId){
        List<Deal__c> dealList =[Select Customer_Background__c,Discount_Justification__c,Equipment_Investment_Background__c,Other_Commentary__c,Proforma__c,RecordTypeId,RecordType.Name from Deal__c where Proforma__c= :proformaId];
        List<Deal__c> insertDealList = new List<Deal__c>();
        if(!DealList.isEmpty()){
            Deal__c objDeal;
            for(Deal__c itrDeal:dealList)
            {
                objDeal=new Deal__c();
                objDeal =itrDeal.clone(false,true,false,false);
                objDeal.Proforma__c = CloneproformaRecId;
                insertDealList.add(objDeal);
            }
            Insert insertDealList;
        }
        return insertDealList;
    }
    public static List<Revenue_Calculator__c> CloneRevenueCalRecord(List<String> proformaId,String CloneproformaRecId){
        List<Revenue_Calculator__c> revCalList =[Select Date__c,Default_Revenue_Calculator__c,Est_1st_Yr_Revenue_Equipment__c,Est_1st_Yr_Revenue_Loan__c
                                                 ,Frappuccino_Units_cups_per_day__c,K_Cup_Units_cases_per_week__c,Non_Dairy_Units_cups_per_day__c,
                                                 Operational_Days_Per_Week__c,Operational_Weeks_Per_Year__c,Opportunity_Name__c,Other_dollars_per_week__c,
                                                 Paper__c,Primary_Revenue_Calculator__c,Proforma_Name__c,Refreshers_Units_cups_per_day__c,SBC_Annual_Pounds__c,
                                                 SBC_K_Cup_Units_cases_per_week__c,SBC_Units_lbs_per_week__c,SBUX_Annual_Pounds__c,SBUX_Cold_Brew_Concentrate_cups_per_day__c,
                                                 SBUX_Cold_Brew_Powder_cups_per_day__c,SBUX_Units_lbs_per_week__c,Syrups_Sauces_Units_cups_esp_per_day__c,Teavana_Cold_Units_gallons_per_day__c,
                                                 Teavana_Hot_Units_cups_per_day__c,Yr_Revenue_Equipment__c,Yr_Revenue_Frappuccino__c,Yr_Revenue_Loan__c,Yr_Revenue_Non_Dairy__c,Yr_Revenue_Other__c,
                                                 Yr_Revenue_Paper__c,Yr_Revenue_Refreshers__c,Yr_Revenue_SBC_K_Cup__c,Yr_Revenue_SBUXColdBrew_Conc__c,Yr_Revenue_SBUXColdBrew_Pwdr__c,Yr_Revenue_SBUX_K_Cup__c,
                                                 Yr_Revenue_Syrups_Sauces__c,Yr_Revenue_Teavana_Cold__c,Yr_Revenue_Teavana_Hot__c,
                                                 RecordTypeId,Revenue_Calculator_Status__c from Revenue_Calculator__c where Proforma_Name__c= :proformaId];
        List<Revenue_Calculator__c> insertRevCalList = new List<Revenue_Calculator__c>();
        if(!revCalList.isEmpty()){
            Revenue_Calculator__c objRevCal;
            for(Revenue_Calculator__c itrRevCal:revCalList)
            {
                objRevCal=new Revenue_Calculator__c();
                objRevCal =itrRevCal.clone(false,true,false,false);
                objRevCal.Date__c = System.Today();
                objRevCal.Default_Revenue_Calculator__c = false;
                objRevCal.Primary_Revenue_Calculator__c = false;
                objRevCal.Proforma_Name__c = CloneproformaRecId;
                objRevCal.Revenue_Calculator_Status__c = null;
                insertRevCalList.add(objRevCal);
            }
            Insert insertRevCalList;
        }
        return insertRevCalList;
    }
}