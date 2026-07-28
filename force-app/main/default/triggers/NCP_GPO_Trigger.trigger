/**
* Trigger Name: NCP_GPO_Trigger
* Created By: Vinod Puvvada
* Created On: 19/1/2020
* Requirement/Project Name: NCPSL-3500 
* Description:This Handler class has  function for  before DML combination(insert,update)
*/
trigger NCP_GPO_Trigger on Group_Purchasing_Organization__c (before update,before insert) {
    
    if(!GlobalUtilities.triggerBypassUser('NCP_GPO_Trigger'))
        {  
            NCP_GPO_TriggerHandler.triggerHandler();
        } 
    
   
    
}