/**
* Class Name: AccountTeamTriggerHandler
* Created By:Hitesh Mittal
* Created On: 11-Feb-2020
* Requirement/Project Name : NCPSL-2561
* Description:This Handler class calls AccountTeamService class for insert, update and delete operation performed on account team members records.
*/
public class AccountTeamTriggerHandler {
    public static void triggerHandler() 
    {
        if (Trigger.isBefore) {	
            if (Trigger.isInsert )
            {
                AccountTeamServices.triggerHandlerInsert(trigger.new);
            }
            if ( Trigger.isUpdate) {
                AccountTeamServices.triggerHandlerUpdate(trigger.new,trigger.old);
            }
            if (Trigger.isDelete){
                AccountTeamServices.triggerHandlerDelete(trigger.old);
            }}
    }
}