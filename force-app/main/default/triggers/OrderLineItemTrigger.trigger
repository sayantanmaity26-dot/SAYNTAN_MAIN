/*
 @Author:-Vinod Puvvada
 @Date Created :- 1st October, 2019
 @Description :- This Trigger is created for Handling Order Item Actions which are Database related
*/

trigger OrderLineItemTrigger on OrderItem (before delete, before insert , after insert, before Update) {
    if(!GlobalUtilities.triggerBypassUser('OrderLineItemTrigger'))
    {  
      OrderLineItemHandler.triggerHandler();
    } 
}