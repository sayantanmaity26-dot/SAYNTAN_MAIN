/*
 * @author          Vinod Puvvada
 * @date Created    23rd June, 2020
 * @requirement     NCPSL- 2757 , Sprint Release 2.2
 * @description     This Trigger will handles the Related_Account__c Object Database Operations
 */
trigger NCP_Related_Account_Trigger on Related_Account__c (before insert, before Update) {
    if(!GlobalUtilities.triggerBypassUser('NCP_Related_Account_Trigger'))
    {  
      NCP_Related_Account_Handler.triggerHandler();
    } 
}