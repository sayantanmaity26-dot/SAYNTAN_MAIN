trigger StandardTaskTrigger on Task (before insert, before update) {
	if(!GlobalUtilities.triggerBypassUser('StandardTaskTrigger')){
      StandardTaskTriggerHandler.triggerHandler();
    }
}
