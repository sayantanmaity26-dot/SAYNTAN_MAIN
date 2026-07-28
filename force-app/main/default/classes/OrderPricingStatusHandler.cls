/**
*    @author :  Cognizant Technology solutions  
*    @description : Created this class to get notification for user when Pricing Status is Error
*	 @lastmodified : 04/15/2025
*/
public class OrderPricingStatusHandler {

    @InvocableMethod
    public static void handlePricingError(List<Id> orderIds) {
        List<Order> orders = [SELECT Id, Order_Number__c, OwnerId FROM Order WHERE Id IN :orderIds];
        sendErrorNotifications(orders);
    }

    private static void sendErrorNotifications(List<Order> orders) {
        for (Order ord : orders) {
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update'].Id;
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setBody('Pricing has NOT been successfully updated on Order - ' + ord.Order_Number__c + '. Please reach out to System Admin for support.');
                notification.setTitle('Pricing Update');
                notification.setSenderId(UserInfo.getUserId()); // Sender is the current user
                notification.setNotificationTypeId(typeId);
                notification.setTargetId(ord.Id);
                notification.send(new Set<String> {ord.OwnerId}); // Send to Order owner
                System.debug('Notification sent successfully.');
            } catch (Exception e) {
                System.debug('Error sending notification: ' + e.getMessage());
            }
        }
    }
}