trigger ContentVersionTrigger on ContentVersion (after insert,after delete,after update, after undelete) {
    
    /*if (Trigger.isInsert) {
        if (Trigger.isAfter) {
            Set<Id> contentIds = new Set<Id>();
            for(ContentVersion eachContentVersions: trigger.new) {
                contentIds.add(eachContentVersions.ContentdocumentId);
            }
        } 
    }*/
    if(!GlobalUtilities.triggerBypassUser('ContentVersionTrigger')){  
    switch on Trigger.operationType {
        when AFTER_INSERT {
            //ContentVersionTriggerHandler.afterInsertHandler(Trigger.new);
        }
        when AFTER_DELETE {
            //ContentVersionTriggerHandler.afterDeleteHandler(Trigger.old);
        }
        when AFTER_UNDELETE {
            //ContentVersionTriggerHandler.afterUndeleteHandler(Trigger.new);
        }
        when AFTER_UPDATE{
            ContentVersionTriggerHandler.afterUpdateHandler((List<ContentVersion>)Trigger.new,(Map<Id,ContentVersion>)Trigger.OldMap);
        }
    }
  }
}