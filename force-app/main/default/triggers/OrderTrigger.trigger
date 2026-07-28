trigger OrderTrigger on Order (before update,before insert,after update,after insert,before delete) {
  if(!GlobalUtilities.triggerBypassUser('OrderTrigger')){
   OrderTriggerHandler.triggerHandler();
 }
}