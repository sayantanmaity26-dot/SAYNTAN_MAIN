/**
* @Description : Created for Account Notification of Rep Account Status
* @Author : Cognizant Technology solutions  
* @Last Modified On : April 24, 2025
**/
public class RepresentAccountPricingStatusHandler {
    @InvocableMethod
    public static void handlePricingStatusUpdate(List<String> accountIds) {
        List<Account> accounts = [SELECT Id, Name, SAP_Ext_ID__c, Pricing_Status__c, Pricing_update_button_click_userid__c FROM Account WHERE Id IN :accountIds];
        sendErrorNotifications(accounts);
    }
 
    private static void sendErrorNotifications(List<Account> accounts) {
        for (Account acc : accounts) {
            try {
                Id typeId = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Account_Pricing_Update' LIMIT 1].Id;
                sendNotification(acc, typeId, 'Pricing has NOT been successfully updated on Account ' + acc.SAP_Ext_ID__c + ' - ' + acc.Name + '.', acc.Pricing_update_button_click_userid__c);
            } catch (Exception e) {
                System.debug('Error sending notification for Account: ' + acc.Name + ' - ' + e.getMessage());
            }
        }
    }
   
    private static void sendNotification(Account acc, Id typeId, String body, Id userId) {
        try {
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setBody(body);
            notification.setTitle('Pricing Update');
            notification.setSenderId(userId); // Sender is the current user
            notification.setNotificationTypeId(typeId);
            notification.setTargetId(acc.Id);
            notification.send(new Set<String> {userId}); // Send to the current user
            System.debug('Notification sent successfully for Account: ' + acc.Name + ' to User: ' + userId);
        } catch (Exception e) {
            System.debug('Error sending notification: ' + e.getMessage());
        }
    }
}