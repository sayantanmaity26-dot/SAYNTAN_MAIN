/*
 * @author          Vinod Puvvada
 * @date Created    09rd July, 2020
 * @requirement     NCPSL- 2757 , Sprint Release 2.2
 * @description     This is a Handler Class for NCP_Related_Account_Trigger and handles the before Insert and before update 
 * 					database Operations
 */
public class NCP_Related_Account_Handler {
    public static void triggerHandler()
    {
        
        // Get the Authorized User For this trigger to Run From Custom Label
        Boolean userCheck = (System.label.Related_Account_Trigger_User_Name).contains(UserInfo.getName());
        
        // Before Trigger Mode
        // AccountToRATriggerCall.accountToRACall will indicates whether the Trigger is called by Account After Delete Operation or not 
        if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate) && (userCheck || AccountToRATriggerCall.accountToRACall))
        {
            NCP_Related_Account_Services.checkForRelated_Account_SAP_Ext_ID( (List<Related_Account__c>)Trigger.new );
        }
        
    }
}