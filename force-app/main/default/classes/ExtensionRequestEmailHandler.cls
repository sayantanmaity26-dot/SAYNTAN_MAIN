/**
* Class Name: ExtensionRequestEmailHandler
* Created By: Cognizant
* Requirement/Project Name: NCPSL-23595 
* @lastmodified : 9/4/2025
* Description: Email service handler to capture SAP ID from email body, update Account, and notify on errors.
*/
global class ExtensionRequestEmailHandler implements Messaging.InboundEmailHandler {

    public static String NPS_SALESFORCE_ADMIN = 'US: NPS Salesforce Admin';

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        String serviceAddress = Label.Extension_Email_Service_Address;

        try {
            String body = email.plainTextBody;

            // Parse only 10-digit SAP ID
            Pattern p = Pattern.compile('\\b\\d{10}\\b');
            Matcher m = p.matcher(body);

            String sapId = null;
            if (m.find()) {
                sapId = m.group();
            }

            if (String.isBlank(sapId)) {
                logAndNotify(email.toAddresses, serviceAddress, email.subject,
                    'No valid 10-digit SAP ID found in email.',
                    'Missing SAP ID', 26);
                return result;
            }

            List<Account> matchedAccounts = [
                SELECT Id, Name, SAP_Ext_ID__c
                FROM Account
                WHERE SAP_Ext_ID__c = :sapId
                LIMIT 1
            ];

            if (matchedAccounts.isEmpty()) {
                logAndNotify(email.toAddresses, serviceAddress, email.subject,
                    'No matching Account for SAP ID: ' + sapId,
                    'Unmatched SAP ID', 35);
                return result;
            }

            Account acc = matchedAccounts[0];

            List<Extension_Request__c> inProgressRequests = [
                SELECT Id
                FROM Extension_Request__c
                WHERE AccountID__c = :acc.Id AND Extension_Status__c = 'Extension In Progress'
            ];

            if (inProgressRequests.size() == 1) {
                acc.Captured_SAP_From_Email__c = sapId;
                acc.Reset_Extension_Flag__c = true;
                update acc;
            } else {
                logAndNotify(email.toAddresses, serviceAddress, email.subject,
    				'Expected exactly one Extension Request in progress for Account "' + acc.Name + '" (SAP ID: ' + acc.SAP_Ext_ID__c + '), but found: ' + inProgressRequests.size(),
    				'No Extension In Progress', 57);
            }

        } catch (Exception e) {
            logAndNotify(email.toAddresses, serviceAddress, email.subject,
                'Error processing inbound email: ' + e.getMessage(),
                'Email Processing Error', 17);
        }

        return result;
    }

    private void logAndNotify(List<String> toAddresses, String serviceAddress, String subject,
                              String message, String type, Integer lineNum) {
        try {
            insert new Exception_Log__c(
                Exception_Message__c = message,
                Exception_Type__c = type,
                Class_Name__c = 'ExtensionRequestEmailHandler',
                Method_Name__c = 'handleInboundEmail',
                Line_Number__c = lineNum
            );
        } catch (Exception logEx) {
            //System.debug('Failed to insert Exception_Log__c: ' + logEx.getMessage());
        }

        List<String> recipients = new List<String>();
        for (String addr : toAddresses) {
            if (!addr.equalsIgnoreCase(serviceAddress)) {
                recipients.add(addr);
            }
        }

        if (!recipients.isEmpty()) {
            sendExtensionErrorEmail(recipients, subject, message, type);
        }
    }

    private static void sendExtensionErrorEmail(List<String> recipients, String subject, String message, String type) {
        try {
            OrgWideEmailAddress owea = !Test.isRunningTest()
                ? [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = :NPS_SALESFORCE_ADMIN LIMIT 1]
                : new OrgWideEmailAddress();

            List<EmailTemplate> templates = [
                SELECT Id, HtmlValue, Subject
                FROM EmailTemplate
                WHERE DeveloperName = 'ExtensionErrorNotificationTemplate_1756888853976'
                LIMIT 1
            ];

            if (templates.isEmpty()) {
                //System.debug('Email template not found: ExtensionErrorNotificationTemplate');
                return;
            }

            EmailTemplate template = templates[0];

            Map<String, String> tokenMap = new Map<String, String>{
                '{Error.Type}' => type,
                '{Error.Message}' => message,
                '{Email.Subject}' => subject
            };

            String htmlBody = template.HtmlValue;
            String emailSubject = template.Subject;

            for (String token : tokenMap.keySet()) {
                htmlBody = htmlBody.replace(token, tokenMap.get(token));
                emailSubject = emailSubject.replace(token, tokenMap.get(token));
            }

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(recipients);
            email.setOrgWideEmailAddressId(owea.Id);
            email.setSubject(emailSubject);
            email.setHtmlBody(htmlBody);
            email.setSaveAsActivity(false);

            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        } catch (Exception e) {
            //System.debug('Failed to send extension error email: ' + e.getMessage());
        }
    }
}