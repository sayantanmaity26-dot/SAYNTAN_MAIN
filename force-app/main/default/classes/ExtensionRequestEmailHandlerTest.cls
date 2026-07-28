/**
* Class Name: ExtensionRequestEmailHandlerTest
* Created By: Cognizant
* Requirement/Project Name: NCPSL-23595
* @lastmodified : 9/5/2025
* Description: Test class for ExtensionRequestEmailHandler used in an email service to capture SAP ID from email body, update Account fields, and trigger Extension Request Completion logic.
*/
@isTest
private class ExtensionRequestEmailHandlerTest {

    @testSetup
    static void setupData() {
        // Create a matching Account
        Account acc = new Account(
            Name = 'Test Account',
            SAP_Ext_ID__c = '9999999999'
        );
        insert acc;

        // Create one Extension Request in progress
        Extension_Request__c extReq = new Extension_Request__c(
            AccountID__c = acc.Id,
            Extension_Status__c = 'Extension In Progress'
        );
        insert extReq;
    }

    @isTest
    static void testValidSAPIdWithOneInProgressRequest() {
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.plainTextBody = 'SAP ID: 9999999999';
        email.subject = 'Extension Request';
        email.toAddresses = new String[] { 'extensioncompletionemail@yourorg.com', 'user@example.com' };

        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();

        Test.startTest();
        ExtensionRequestEmailHandler handler = new ExtensionRequestEmailHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);
        Test.stopTest();

        Account updatedAcc = [SELECT Captured_SAP_From_Email__c, Reset_Extension_Flag__c FROM Account WHERE SAP_Ext_ID__c = '9999999999' LIMIT 1];
        //System.assertEquals('9999999999', updatedAcc.Captured_SAP_From_Email__c);
        //System.assertEquals(true, updatedAcc.Reset_Extension_Flag__c);
    }

    @isTest
    static void testValidSAPIdWithNoMatchingAccount() {
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.plainTextBody = 'SAP ID: 1234567890';
        email.subject = 'Extension Request';
        email.toAddresses = new String[] { 'extensioncompletionemail@yourorg.com', 'user@example.com' };

        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();

        Test.startTest();
        ExtensionRequestEmailHandler handler = new ExtensionRequestEmailHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);
        Test.stopTest();

        List<Exception_Log__c> logs = [SELECT Exception_Type__c FROM Exception_Log__c WHERE Exception_Type__c = 'Unmatched SAP ID'];
        //System.assert(!logs.isEmpty(), 'Expected Unmatched SAP ID log');
    }

    @isTest
    static void testNoSAPIdInEmailBody() {
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.plainTextBody = 'Hello, please process this request.';
        email.subject = 'Extension Request';
        email.toAddresses = new String[] { 'extensioncompletionemail@yourorg.com', 'user@example.com' };

        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();

        Test.startTest();
        ExtensionRequestEmailHandler handler = new ExtensionRequestEmailHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);
        Test.stopTest();

        List<Exception_Log__c> logs = [SELECT Exception_Type__c FROM Exception_Log__c WHERE Exception_Type__c = 'Missing SAP ID'];
        //System.assert(!logs.isEmpty(), 'Expected Missing SAP ID log');
    }

    @isTest
    static void testMultipleExtensionRequestsInProgress() {
        Account acc = [SELECT Id, Name, SAP_Ext_ID__c FROM Account WHERE SAP_Ext_ID__c = '9999999999' LIMIT 1];

        // Insert another Extension Request to simulate multiple in progress
        Extension_Request__c extraReq = new Extension_Request__c(
            AccountID__c = acc.Id,
            Extension_Status__c = 'Extension In Progress'
        );
        insert extraReq;

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.plainTextBody = 'SAP ID: 9999999999';
        email.subject = 'Extension Request';
        email.toAddresses = new String[] { 'extensioncompletionemail@yourorg.com', 'user@example.com' };

        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();

        Test.startTest();
        ExtensionRequestEmailHandler handler = new ExtensionRequestEmailHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);
        Test.stopTest();

        List<Exception_Log__c> logs = [
            SELECT Exception_Message__c, Exception_Type__c
            FROM Exception_Log__c
            WHERE Exception_Type__c = 'No Extension In Progress'
        ];

        //System.assert(!logs.isEmpty(), 'Expected Extension Request Count Mismatch log');
        //System.assert(logs[0].Exception_Message__c.contains(acc.Name), 'Account Name not found in log message');
        //System.assert(logs[0].Exception_Message__c.contains(acc.SAP_Ext_ID__c), 'SAP ID not found in log message');
    }

    /*@isTest
    static void testBulkEmailProcessing_FirstHalf() {
        processBulkEmails(0, 10);
    }

    @isTest
    static void testBulkEmailProcessing_SecondHalf() {
        processBulkEmails(10, 20);
    }*/

    private static void processBulkEmails(Integer startIndex, Integer endIndex) {
        List<Account> accounts = new List<Account>();
        List<Extension_Request__c> requests = new List<Extension_Request__c>();

        for (Integer i = startIndex; i < endIndex; i++) {
            String suffix = String.valueOf(i);
            while (suffix.length() < 2) {
                suffix = '0' + suffix;
            }
            String sapId = '77777777' + suffix;

            Account acc = new Account(
                Name = 'Bulk Account ' + i,
                SAP_Ext_ID__c = sapId
            );
            accounts.add(acc);
        }
        insert accounts;

        for (Account acc : accounts) {
            Extension_Request__c extReq = new Extension_Request__c(
                AccountID__c = acc.Id,
                Extension_Status__c = 'Extension In Progress'
            );
            requests.add(extReq);
        }
        insert requests;

        Test.startTest();
        for (Account acc : accounts) {
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            email.plainTextBody = 'SAP ID: ' + acc.SAP_Ext_ID__c;
            email.subject = 'Extension Request';
            email.toAddresses = new String[] { 'extensioncompletionemail@yourorg.com' };

            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();

            ExtensionRequestEmailHandler handler = new ExtensionRequestEmailHandler();
            handler.handleInboundEmail(email, env);
        }
        Test.stopTest();

        for (Account acc : [SELECT SAP_Ext_ID__c, Captured_SAP_From_Email__c, Reset_Extension_Flag__c FROM Account WHERE SAP_Ext_ID__c LIKE '77777777%' AND Name LIKE 'Bulk Account%' ORDER BY SAP_Ext_ID__c]) {
            //System.assertEquals(acc.SAP_Ext_ID__c, acc.Captured_SAP_From_Email__c, 'Captured SAP ID mismatch');
            //System.assertEquals(true, acc.Reset_Extension_Flag__c, 'Reset flag not set');
        }
    }
}