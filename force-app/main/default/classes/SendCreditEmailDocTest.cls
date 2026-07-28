/**
* Class Name: SendCreditEmailDocTest
* Created By:Cognizant
* Requirement/Project Name:Release 5 Sprint 1
* Description:Apex Test class for the SendCreditDocumentEmail class.
*/
@isTest(seeAllData=false)
private class SendCreditEmailDocTest {
    @testSetup
    static void setup() {
        //Creating Account
        List<Account> accList =  TestDataFactory.createAccounts();
        //Creating Contract
        NCP_Contract__c contractVar = new NCP_Contract__c(Account__c = accList[0].Id, Name= 'Credit Email Test',Contract_Start_Date__c = system.Today());
        Insert contractVar;
        //Creating Document
        ContentVersion cv = new ContentVersion(Title = 'Test Document' ,PathOnClient = 'TestDocument.pdf',VersionData = Blob.valueOf('Test Content'),IsMajorVersion=true);
        Insert cv;
    }
    @isTest
    static void SendCreditDocumentTest(){
        List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        ContentVersion contentRecord = [Select Id,Title from ContentVersion LIMIT 1];
        String toEmail = 'abc@test.com;abc2@test.com'; //added Semi-colon as a part of NCPSL-23861
        String subject = 'Credit Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        String bodyEmail = 'Hi Credit Team'+'\n'+'Please see attached Credit documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n'+System.Label.TaxEmailEmailCaptureStart + accRecord.Id + System.Label.TaxEmailEmailCaptureStartEnd;
        paraMeters.add(contentRecord.Id);
        paraMeters.add(bodyEmail);
        paraMeters.add(subject);        
        paraMeters.add(toEmail);
        flowinputId.add(paraMeters);
        Test.startTest();
        SendCreditDocumentEmail.SendEmailTax(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from EmailMessage]); 
    }
 @isTest
    static void SendEmailTaxTestNegative(){
        List<List<String>> flowinputId = new List<List<String>>();
        List<String> paraMeters = New List<String>();
        Account accRecord = [Select Id,Name,SAP_Ext_ID__c from Account LIMIT 1];
        ContentVersion contentRecord = [Select Id,Title from ContentVersion LIMIT 1];
        String toEmail = 'abc@test.com;abc2@test.com'; //added Semi-colon as a part of NCPSL-23861
        String subject = 'Credit Document – '+accRecord.Name+' - '+accRecord.SAP_Ext_ID__c;
        String bodyEmail = 'Hi Credit Team'+'\n'+'Please see attached Credit documentation for the following account.'+'\n'+'Account Name:'+accRecord.Name+'\n'+'Account SAP ID:'+accRecord.SAP_Ext_ID__c+'\n'+'Thanks,'+'\n'+System.Label.TaxEmailEmailCaptureStart + accRecord.Id + System.Label.TaxEmailEmailCaptureStartEnd;
        paraMeters.add(contentRecord.Id);
        paraMeters.add(bodyEmail);
        paraMeters.add(subject);    
        flowinputId.add(paraMeters);
        Test.startTest();        
        SendCreditDocumentEmail.SendEmailTax(flowinputId);
        Test.stopTest();
        System.assertEquals(1,[SELECT COUNT() from Exception_Log__c]); 
    }    
    
}