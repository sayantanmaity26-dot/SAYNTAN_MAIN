/**
* Author: Ankita
* Jira Story No: NCPSL-21494
* Description:After insert opportunity, have to handle recursive trigger call if required.
*/
trigger NCP_Opportunity_Product_Trigger on OpportunityLineItem (after insert) {
    if ( !GlobalUtilities.triggerBypassUser('AccountTrigger') ) {
        if(trigger.isAfter && trigger.isInsert){
            if(!OppLineItemServices.isTriggered){
                OppLineItemHandler.triggerHandler(trigger.new);
            }
        }
    }

}