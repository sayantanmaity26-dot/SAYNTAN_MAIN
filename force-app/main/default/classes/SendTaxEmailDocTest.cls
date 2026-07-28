/**
* Class Name: SendTaxEmailDocTest
* Created By:Cognizant
* Requirement/Project Name:Release 2 Sprint 1: AZDO-1453885
* Description:Apex Test class for the SendTaxEmailDoc class and CaptureEmailToTax.
*/
@isTest(seeAllData=false)
private class SendTaxEmailDocTest {
    @testSetup
    static void setup() {
        //Creating Account
        List<Account> accList =  NCP_testUtilityClasses.createAccounts();
        //Creating Contract
        NCP_Contract__c contractVar = new NCP_Contract__c(Account__c = accList[0].Id, Name= 'Tax Email Test',Contract_Start_Date__c = system.Today());
        Insert contractVar;
        //Creating Document
        ContentVersion cv = new ContentVersion(Title = 'Test Document' ,PathOnClient = 'TestDocument.pdf',VersionData = Blob.valueOf('Test Content'),IsMajorVersion=true);
        Insert cv;
    }
    @isTest
    static void SendEmailTaxTest(){
        List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        ContentVersion contentRecord = [Select Id,Title from ContentVersion LIMIT 1];
        String subject = 'Tax Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        String bodyEmail = 'Hi Tax Team'+'\n'+'Please see attached tax documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n'+System.Label.TaxEmailEmailCaptureStart + accRecord.Id + System.Label.TaxEmailEmailCaptureStartEnd;
        paraMeters.add(contentRecord.Id);
        paraMeters.add(bodyEmail);
        paraMeters.add(subject);
        paraMeters.add(System.Label.TaxEmailCCAddress);
        paraMeters.add('Yes');
        flowinputId.add(paraMeters);
        Test.startTest();
        SendTaxEmailDoc.SendEmailTax(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]); 
    }
 @isTest
    static void SendEmailTaxTestNegative(){
        List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        ContentVersion contentRecord = [Select Id,Title from ContentVersion LIMIT 1];
        String subject = 'Tax Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        String bodyEmail = 'Hi Tax Team'+'\n'+'Please see attached tax documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n'+System.Label.TaxEmailEmailCaptureStart + accRecord.Id + System.Label.TaxEmailEmailCaptureStartEnd;
        paraMeters.add(contentRecord.Id);
        paraMeters.add(bodyEmail);
        paraMeters.add(subject);
        paraMeters.add('Yes');
        flowinputId.add(paraMeters);
        Test.startTest();
        SendTaxEmailDoc.SendEmailTax(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from Exception_Log__c]); 
    }    
    @isTest
    static void CaptureEmailToTaxTest(){
        CaptureEmailToTax objVar = new CaptureEmailToTax();
        List<string> emails = new List<string>{'test3@test.com','test1@test.com'};
        List<string> ccEmails = new List<string>{'test3@test.com','test1@test.com'};
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        system.debug(accRecord);
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Tax Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        email.plainTextBody = 'Hi Tax Team'+'\n'+'Please see attached tax documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n'+System.Label.TaxEmailEmailCaptureStart + accRecord.Id + System.Label.TaxEmailEmailCaptureStartEnd;
        envelope.fromAddress = 'test@test.com';
        email.toAddresses = emails;
        email.ccAddresses = ccEmails;
        email.fromAddress = 'test2@test.com';
        Messaging.InboundEmail.TextAttachment tAttachment = new Messaging.InboundEmail.TextAttachment();
        tAttachment.Filename = 'test.pdf';
        tAttachment.body = 'my attachment text';
        email.textAttachments = new Messaging.inboundEmail.TextAttachment[] { tAttachment }; 
        Messaging.InboundEmail.BinaryAttachment binaryAttachment = new Messaging.InboundEmail.BinaryAttachment();
        binaryAttachment.Filename = 'test.pdf';
        binaryAttachment.body = blob.valueOf('my attachment text');
        email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] { binaryattachment };  
        Test.startTest();
        Messaging.InboundEmailResult result = objVar.handleInboundEmail(email, envelope);
        Test.stopTest();
        System.assertEquals(result.success,true);
    }
    @isTest
    static void CaptureEmailToTaxTestNegative(){
        CaptureEmailToTax objVar = new CaptureEmailToTax();
        List<string> emails = new List<string>{'test3@test.com','test1@test.com'};
        List<string> ccEmails = new List<string>{'test3@test.com','test1@test.com'};
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        system.debug(accRecord);
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Tax Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        email.plainTextBody = 'Hi Tax Team'+'\n'+'Please see attached tax documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n';
        envelope.fromAddress = 'test@test.com';
        email.toAddresses = emails;
        email.ccAddresses = ccEmails;
        email.fromAddress = 'test2@test.com';
        Test.startTest();
        Messaging.InboundEmailResult result = objVar.handleInboundEmail(email, envelope);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from Exception_Log__c]);
    }
}