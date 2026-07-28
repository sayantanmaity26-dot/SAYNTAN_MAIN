/**
*    @author :  Cognizant Technology solutions  
*    @description : Created this class to get notification for user when Pricing Status is Error
*	 @lastmodified : 04/15/2025
*/
public class OpportunityPricingStatusHandler {
    @InvocableMethod
    public static void handlePricingError(List<Id> opportunityIds) {
        List<Opportunity> opportunities = [SELECT Id, Name, OwnerId FROM Opportunity WHERE Id IN :opportunityIds];
        sendErrorNotifications(opportunities);
    }

    private static void sendErrorNotifications(List<Opportunity> opportunities) {
        for (Opportunity opp : opportunities) {
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has NOT been successfully updated on Opportunity - ' + opp.Name + '. Please reach out to System Admin for support.');
                notification.setTitle('Pricing Update');
                notification.setSenderId(UserInfo.getUserId()); // Sender is the current user
                notification.setNotificationTypeId(typeId);
                notification.setTargetId(opp.Id);
                notification.send(new Set<String> {opp.OwnerId}); // Send to Opportunity owner
                System.debug('Notification sent successfully.');
            } catch (Exception e) {
                System.debug('Error sending notification: ' + e.getMessage());
            }
        }
    }
}