trigger AccountTeamBeforeUpdate on AccountTeamMember (before insert,before update,before delete) {
	
    if(!GlobalUtilities.triggerBypassUser('AccountTeamBeforeUpdate')){
        AccountTeamTriggerHandler.triggerHandler();
    }
}