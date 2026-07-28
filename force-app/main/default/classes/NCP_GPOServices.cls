/**
* Class Name: NCP_GPOServices
* Created By: Vinod Puvvada
* Created Date: 19/1/2020
* Requirement/Project Name: NCPSL-3500,NCPSL-3697 
* Description:This Class checks the upserted GPO Record's Valid From and Valid To Dates are not Overlapped with any Other GPO Records
	 with respect to their Parent Account. And Additionally , it checks for whether the Valid To date is after the Valid From Date or not?	
*/

public without sharing class NCP_GPOServices {
    
    public static void checkForActiveGPORecords(List<Group_Purchasing_Organization__c> GPOList)
    {
        set<id> accIdList = new set<id>();
        
        // Adding all the Related Account Ids to List based on the GPOList(which is Trigger.new())
        for(Group_Purchasing_Organization__c GPO : GPOList)
        {
            accIdList.add(GPO.Account__c);
        }
        
        //Check for 'Valid from' Date is greater than 'Valid To Date' 
        NCP_GPOServices.checkValidFromDateIsGreater(GPOList);
        
        //Pass the all the GPO records for to check whether , 'valid from' date and 'valid to' date will be overlapps or not, if overlapps 
        //then, error should be thrown 
        NCP_GPOServices.checkForOverlappingPeriods(GPOList, accIdList);
        
    }
    
   /**
    This Method checks the upserted GPO Record's Valid From and Valid To Dates are not Overlapped with any Other GPO Records
    with respect to their Parent Account. 	
    **/ 
    public static void checkForOverlappingPeriods(List<Group_Purchasing_Organization__c> GPOList, set<id> accIdList){
        Map<Id, List<Group_Purchasing_Organization__c>> GPOs_OrderedByAccount = new Map<Id, List<Group_Purchasing_Organization__c>>();
        Map<Id, List<Group_Purchasing_Organization__c>> GPOs_OrderByAccountTriggerList = new Map<Id, List<Group_Purchasing_Organization__c>>();
        Map<Id, String> accNameMap = new Map<Id, String>();
        
        /** This is to store the Account Id and its Name in a Map **/
        if(!accIdList.isEmpty())
        {
            for(Account daAcc: [select name from Account where Id IN:accIdList])
            {
                accNameMap.put(daAcc.Id, daAcc.Name);
            }
            
            List<Group_Purchasing_Organization__c> glist=[select id, CPI_Active__c,Account__c,Valid_From__c, Valid_To__c from Group_Purchasing_Organization__c where  (Account__c in:accIdList) ];
            
             /** This returns a Map GPO's Account and GPO Object Record with in the Trigger List records **GPOList** **/
                GPOs_OrderByAccountTriggerList = getGPOMapping(GPOList);
                
                
                /** Do Validate that the upserted Records has a Unique Period **/
                for(Id daAcc:GPOs_OrderByAccountTriggerList.keyset())
                {
                    doValidateGPOCheckInTriggerList(daAcc, GPOs_OrderByAccountTriggerList, accNameMap);
                }
            
            if(!glist.isEmpty())
            {
                /** Returns Map of GPO's Account and GPO Object Record List **glist** which are already exists in database for that respective Account **/
                GPOs_OrderedByAccount = getGPOMapping(glist);
                
               
                /** Do Validate that the upserted Records has a Unique Period **/
                for(Id daAcc:GPOs_OrderedByAccount.keyset())
                {
                    doValidateGPO(daAcc, GPOs_OrderedByAccount, GPOList, accNameMap);
                }
                
            }
        }
    }
    
   /** The below method will  return a Map of GPO's Account and GPO Object Record List for that respective Account **/
    public static Map<Id, List<Group_Purchasing_Organization__c>> getGPOMapping(List<Group_Purchasing_Organization__c> glist)
    {
        Map<Id, List<Group_Purchasing_Organization__c>> GPOs_OrderedByAccount = new Map<Id, List<Group_Purchasing_Organization__c>>();
        for(Group_Purchasing_Organization__c GPO : glist)
        {
            
            if(GPOs_OrderedByAccount.get(GPO.Account__c) == null)
            {
                List<Group_Purchasing_Organization__c> daGPO = new List<Group_Purchasing_Organization__c>();
                daGPO.add(GPO);
                GPOs_OrderedByAccount.put(GPO.Account__c, daGPO); 
            }   
            else
            {
                List<Group_Purchasing_Organization__c> daGPO = GPOs_OrderedByAccount.get(GPO.Account__c);
                daGPO.add(GPO);
                GPOs_OrderedByAccount.put(GPO.Account__c, daGPO);
            }
        }
        return GPOs_OrderedByAccount;
    }    
    
    
    /**  This Method will Validate the the Inserted /Updated Record has a Unique Period **/
    public static void doValidateGPO(Id daAcc, Map<Id, List<Group_Purchasing_Organization__c>> GPOs_OrderedByAccount, List<Group_Purchasing_Organization__c> GPOList, Map<Id, String> accNameMap)
    {
        Boolean dateCheck;
        for(Group_Purchasing_Organization__c g:GPOList)
        {
            for(Group_Purchasing_Organization__c GPO : GPOs_OrderedByAccount.get(daAcc))
            {     
                dateCheck = ((GPO.Valid_From__c<=g.Valid_From__c && GPO.Valid_To__c>=g.Valid_From__c) ||(GPO.Valid_From__c<=g.Valid_To__c && GPO.Valid_To__c>=g.Valid_To__c)||((GPO.Valid_From__c>g.Valid_From__c && GPO.Valid_To__c>g.Valid_From__c) &&(GPO.Valid_From__c<g.Valid_To__c && GPO.Valid_To__c<g.Valid_To__c)));
                if((g.Id<>GPO.Id) && (g.Account__c==GPO.Account__c) && dateCheck )
                {
                    g.addError(Label.GPO_overlap_error_message+' '+accNameMap.get(g.Account__c)+'.');
                }
            }
        }
    }
    
    /**  This Method will Validate the the Inserted /Updated Record has a Unique Period **/
    public static void doValidateGPOCheckInTriggerList(Id daAcc, Map<Id, List<Group_Purchasing_Organization__c>> GPOs_OrderedByAccount, Map<Id, String> accNameMap)
    {
        
        Boolean dateCheck;
        for(Group_Purchasing_Organization__c g : GPOs_OrderedByAccount.get(daAcc))
        {
            for(Group_Purchasing_Organization__c GPO : GPOs_OrderedByAccount.get(daAcc))
            {     
                dateCheck = ((GPO.Valid_From__c<=g.Valid_From__c && GPO.Valid_To__c>=g.Valid_From__c) ||(GPO.Valid_From__c<=g.Valid_To__c && GPO.Valid_To__c>=g.Valid_To__c)||((GPO.Valid_From__c>g.Valid_From__c && GPO.Valid_To__c>g.Valid_From__c) &&(GPO.Valid_From__c<g.Valid_To__c && GPO.Valid_To__c<g.Valid_To__c)));
                if((g <> GPO) && (g.Account__c==GPO.Account__c) && dateCheck )
                {
                    g.addError(Label.GPO_overlap_error_message+' '+accNameMap.get(g.Account__c)+'.');
                }
            }
        }
    }
    
    
    //NCPSL-3697 This method will check whether the Valid To date is after the Valid From Date for GPO Records 
    public static void checkValidFromDateIsGreater(List<Group_Purchasing_Organization__c> GPOList){
        
        for(Group_Purchasing_Organization__c g:GPOList){
            if((g.Valid_From__c>g.Valid_To__c || g.Valid_From__c==g.Valid_To__c)&& g.Valid_From__c!=null && g.Valid_To__c!=null){
                String ErrorMessage=Label.GPO_Date_Validation;
                g.addError(ErrorMessage);
            }
        }
    }
}
