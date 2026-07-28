/**
* Class Name: NCP_GPO_TriggerHandler
* Created By: Vinod Puvvada
* Created On: 19/1/2020
* Requirement/Project Name: NCPSL-3500 
* Description:This Handler class has  function for  before DML combination(insert,update)
*/
public class NCP_GPO_TriggerHandler {
    public static void triggerHandler() {
        if (Trigger.isExecuting) {
            // Before Insert Or Before Update
            NCP_GPOServices.checkForActiveGPORecords((List<Group_Purchasing_Organization__c>) Trigger.new);
        }
    }
}
