trigger QuoteTrigger on Quote (before delete,after update) {
    system.debug('inside trigger');
  if(!GlobalUtilities.triggerBypassUser('QuoteTrigger')){
    QuoteTriggerHandler.triggerHandler();
  }
}