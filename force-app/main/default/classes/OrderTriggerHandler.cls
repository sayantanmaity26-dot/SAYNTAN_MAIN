/*
 * @Author:         Ryan Bailey (Accenture)
 * @Date Created:   11/13/2019
 * @Description:    Handler Class for Order Trigger
 * 
 */
public class OrderTriggerHandler {
  public static void triggerHandler() {
         if (Trigger.isExecuting) {
       beforeTriggersHandler();
           afterTriggersHandler();			 
     }
           
  } 
  public static void beforeTriggersHandler(){
  if (Trigger.isBefore) {
              if (Trigger.isInsert) {
                  OrderServices.setPricebookId(Trigger.new);
              }
              if (Trigger.isUpdate) {
                  //Added OrderServices.handleOrderStatusChange as a part of NCPSL_16651 Release 4.3 sprint2
                 OrderServices.validateOLIsReadyForSubmit(Trigger.new,(Map<Id,Order>)Trigger.oldMap);
                 OrderServices.handleOrderStatusChange(Trigger.new,(Map<Id,Order>)Trigger.newMap,(Map<Id,Order>)Trigger.oldMap);
              }
          } 
  }
   public static void afterTriggersHandler(){	
   if (Trigger.isAfter) {
              if (Trigger.isInsert) {
                  OrderServices.updateRecTypeIntegrationOrders(Trigger.new);                    
              }
              if (Trigger.isUpdate) {
                OrderServices.updateRecordType(Trigger.old,Trigger.new);
                  
                //Added by Vinod Puvvada as part of NCPSL- 11522 Release 3.0 Sprint 3
                OrderServices.checkForOrderStatusUpdate( (Map<Id,Order>)Trigger.oldMap, Trigger.new); 
              }
          } 
 }
}