/**
* Trigger Name      : AccountTrigger
* Last Modified On  : 31-July-2020, Sprint 2.2
* Last Modified By  : Vinod Puvvada - Accenture
* Description       : This is a triggger created for Account Object to handle its DML Operations
*/
trigger AccountTrigger on Account(after insert, after update, before update, before insert, after delete) {
    //Added if condition as a Part of NCPSL-18759
    Boolean Nottrigger = FeatureManagement.checkPermission('ByPass_Territory_Publish');
    if(Nottrigger){
        //System.debug('Execute');
       // return;
    }
    else{
    if ( !GlobalUtilities.triggerBypassUser('AccountTrigger') ) {
        
        AccountTriggerHandler.triggerHandler();
    }
    }
}