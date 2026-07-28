/**
*    @author :  Cognizant Technology solutions  
*    @description : Created this class to get notification for user when Pricing Status is Error
*	 @lastmodified : 04/15/2025
*/
public class QuotePricingStatusHandler {
    @InvocableMethod
    public static void handlePricingError(List<Id> quoteIds) {
        List<Quote> q = [SELECT Id, Name, OwnerId FROM Quote WHERE Id IN :quoteIds];
        sendErrorNotifications(q);
    }

    private static void sendErrorNotifications(List<Quote> q) {
        for (Quote qu : q) {
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has NOT been successfully updated on Quote - ' + qu.Name + '. Please reach out to System Admin for support.');
                notification.setTitle('Pricing Update');
                notification.setSenderId(UserInfo.getUserId()); // Sender is the current user
                notification.setNotificationTypeId(typeId);
                notification.setTargetId(qu.Id);
                notification.send(new Set<String> {qu.OwnerId}); // Send to Quote owner
                System.debug('Notification sent successfully.');
            } catch (Exception e) {
                System.debug('Error sending notification: ' + e.getMessage());
            }
        }
    }
}