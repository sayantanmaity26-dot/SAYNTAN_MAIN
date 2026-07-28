/**
* Class Name: StandardTaskTriggerHandler
* Created By:Hitesh Mittal 
* Created On: 3/5/2020
* Requirement/Project Name:Sprint 1 MVP+: NCPSL-4112 
* Description:This Handler class has genericized sections for each before/after DML combination(insert,update)
*/
public class StandardTaskTriggerHandler {
 //Methods ran if user does not bypass triggers
    private StandardTaskTriggerHandler(){
        //Empty Constructor
    }
    public static void triggerHandler() {
            // Before triggers
                if (Trigger.isExecuting && Trigger.isBefore && Trigger.isInsert) 
                {
                    StandardTaskServices.taskToQueue((List<Task>) Trigger.new,(Map<Id,Task>) Trigger.oldMap,'Ins');
                    
                    /** Added as part of NCPSL-8104 Release 2.2 By Vinod Puvvada **/
                    StandardTaskServices.doValidateWhatId((List<Task>) Trigger.new);
                    
                    /**Added as a part of NCPSL-14828**/
                    StandardTaskServices.updateReminderDateFSMChangeTask((List<Task>) Trigger.new);
                    /** Added as part of NCPSL-13649 Release 4.0 By Souparna Bosu**/
                    StandardTaskServices.updateTAtransferFlagTask((List<Task>) Trigger.new);
                }
           // Before Update
           		  if (Trigger.isExecuting && Trigger.isBefore && Trigger.isUpdate) 
                  {
					/** Added as part of NCPSL-8104 Release 2.2 By Vinod Puvvada **/
                        StandardTaskServices.doValidateWhatId((List<Task>) Trigger.new);
                  }
                
    }
}
