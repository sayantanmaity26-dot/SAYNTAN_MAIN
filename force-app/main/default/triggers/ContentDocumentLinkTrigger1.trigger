trigger ContentDocumentLinkTrigger1 on ContentDocumentLink (after insert,after delete,after undelete) {
if(!GlobalUtilities.triggerBypassUser('ContentDocumentLinkTrigger1')){  
    switch on Trigger.operationType {
        when AFTER_INSERT {
            ContentDocumentLinkTriggerHandler.afterInsertHandler(Trigger.new);
        }
        /*
        when AFTER_DELETE {
            ContentDocumentLinkTriggerHandler.afterDeleteHandler(Trigger.old);
        }
        when AFTER_UNDELETE {
            ContentDocumentLinkTriggerHandler.afterUndeleteHandler(Trigger.new);
        }*/
    }
  }
}