trigger AccountAfterUpdate on Account (after update , after insert) {
	if(!GlobalUtilities.triggerBypassUser('AccountAfterUpdate')){
      AccountTriggerHandler.triggerHandler();
    }    
}