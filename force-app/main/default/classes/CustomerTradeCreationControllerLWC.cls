/**
* Class Name: CustomerTradeCreationControllerLWC
* Created By:Cognizant
* Requirement/Project Name:Release 6.0 Sprint 4: NCPSL-19778
* Description:This class is use via screen flow to create initial records for the customer trade object and also use as a controllor for the LWC component.
*/
public with sharing class CustomerTradeCreationControllerLWC {
    
    @InvocableMethod(label='Create Customer Trade' description='Create initial Customer trade records' category='Customer Trade')
    public static void createCustomerTrade(List<String> DealId) {
        try{
            String Customertradetype;
            Id RecordtypeIdct;
            List<Deal__c> DealRec = [Select Id, RecordtypeId, RecordType.name from Deal__c where Id= :DealId]; 
            List<Proforma_Product_Type__mdt> ProductList = [Select MasterLabel from Proforma_Product_Type__mdt where Active__c = True AND Product_Mix__c = 'Coffee'];
            List<Customer_Trade__c> CustomertradeList = new List<Customer_Trade__c>();
            Customer_Trade__c RecordCt;
            if(DealRec[0].RecordType.name == 'New Deal'){
                Customertradetype = 'New';
                RecordtypeIdct = getRecordTypeIdbyName('New_Deal_Customer_Trade');
                CustomertradeList = [Select Id From Customer_Trade__c where Deal__c = :DealId And RecordtypeId = :RecordtypeIdct];
            }else{
                Customertradetype = 'Existing';
                RecordtypeIdct = getRecordTypeIdbyName('Existing_Deal_Customer_Trade');
                CustomertradeList = [Select Id From Customer_Trade__c where Deal__c = :DealId And RecordtypeId = :RecordtypeIdct];
            }
            
            if(CustomertradeList.isEmpty()){
                for(Proforma_Product_Type__mdt itr : ProductList){
                    RecordCt = new Customer_Trade__c();
                    RecordCt.Deal__c = DealRec[0].Id;
                    RecordCt.Product_Category__c = itr.MasterLabel;
                    RecordCt.RecordtypeId = RecordtypeIdct;
                    RecordCt.Proposed_Discount_Off_List__c =0;
                    RecordCt.Coffee_Volume_Rebate_R_G_Lb__c =0;
                    RecordCt.Non_Coffee_Rebate_of_NPS__c =0;
                    RecordCt.Contract_Marketing_Support_of_NPS__c =0;
                    RecordCt.Contract_Marketing_Support_R_G_Lb__c =0;
                    RecordCt.Equipment_Allowance_R_G_Lb__c =0;
                    RecordCt.Teavana_Rebate_of_NPS__c =0;
                    if(Customertradetype == 'New'){
                        RecordCt.Contract_Marketing_Year_1__c =0;
                        RecordCt.Contract_Marketing_Ongoing_Annual__c =0;
                        RecordCt.Equipment_Allowance_Year_1__c =0;
                        RecordCt.Equipment_Allowance_Ongoing_Annual__c =0;
                    }else{
                        RecordCt.Coffee_Growth_Rebate_LB__c =0;
                        RecordCt.Coffee_Growth_Rebate_of_NPS__c =0;
                        RecordCt.Tiered_Rebate_of_NPS__c =0;
                        RecordCt.Contract_Marketing_Annual_Cost__c =0;
                        RecordCt.Equipment_Allowance_Annual_Cost__c =0;
                    }
                    CustomertradeList.add(RecordCt);
                }
                if(!CustomertradeList.isEmpty()){
                    insert(CustomertradeList);
                }
            }
        }catch(Exception e)
        {
            system.debug('There is an error in CustomerTradeCreationControllerLWC class'+ e);
        }    
    }
    public static Id getRecordTypeIdbyName(String strRecordTypeName)
    {
        return  Schema.SObjectType.Customer_Trade__c.getRecordTypeInfosByDeveloperName().get(strRecordTypeName).getRecordTypeId();
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Customer_Trade__c> getLists(String DealId, String CustomerTradeType){
        Id RecordtypeIdct;
        List<Customer_Trade__c> CustomerTradeList = new List<Customer_Trade__c>();
        if(CustomerTradeType == 'New'){
            RecordtypeIdct = getRecordTypeIdbyName('New_Deal_Customer_Trade');
            CustomerTradeList = [Select Id,Product_Category__c,Proposed_Discount_Off_List__c ,Coffee_Volume_Rebate_R_G_Lb__c ,Non_Coffee_Rebate_of_NPS__c ,Contract_Marketing_Support_of_NPS__c,
                                 Contract_Marketing_Support_R_G_Lb__c, Equipment_Allowance_R_G_Lb__c ,Teavana_Rebate_of_NPS__c ,Rebate_Structure__c , Rebate_Measure__c , Contract_Marketing_Year_1__c , Contract_Marketing_Ongoing_Annual__c,Equipment_Allowance_Year_1__c,
                                 Equipment_Allowance_Ongoing_Annual__c from Customer_Trade__c where Deal__c = :DealId And RecordtypeId = :RecordtypeIdct];
        }else{
            RecordtypeIdct = getRecordTypeIdbyName('Existing_Deal_Customer_Trade');
            CustomerTradeList = [Select Id,Product_Category__c,Proposed_Discount_Off_List__c ,Coffee_Volume_Rebate_R_G_Lb__c ,Non_Coffee_Rebate_of_NPS__c ,Contract_Marketing_Support_of_NPS__c,
                                 Contract_Marketing_Support_R_G_Lb__c, Equipment_Allowance_R_G_Lb__c ,Teavana_Rebate_of_NPS__c ,Coffee_Growth_Rebate_LB__c , Coffee_Growth_Rebate_of_NPS__c ,Tiered_Rebate_of_NPS__c , Contract_Marketing_Annual_Cost__c,Equipment_Allowance_Annual_Cost__c
                                 from Customer_Trade__c where Deal__c = :DealId And RecordtypeId = :RecordtypeIdct];                
        }           
        return CustomerTradeList;
    }
    
}