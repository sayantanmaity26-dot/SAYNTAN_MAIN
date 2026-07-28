/*
 * @Author 			Ryan Bailey (Accenture)
 * @Date Created 	11/19/2019
 * @Description		Trigger class for the Product2 Salesforce Object
 */
trigger Product2Trigger on Product2 (after insert, after Update) {
    if(!GlobalUtilities.triggerBypassUser('Product2Trigger')){
      Product2TriggerHandler.triggerHandler();
    } 
}