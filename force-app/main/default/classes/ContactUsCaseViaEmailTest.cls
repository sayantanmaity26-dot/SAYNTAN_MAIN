/**
* Class Name: ContactUsCaseViaEmailTest
* Created By:Cognizant
* Requirement/Project Name:E2E Release 3 Sprint 7: Azure 1513674 (Mar 27, 2024)
* Description:Apex Test class for the EquipmentServiceCaseViaEmail class.
*/

@isTest
private class ContactUsCaseViaEmailTest {
    
    @testSetup static void setup() {  
        User testUser = TestDataFactory.createTestUser(null,[Select id from Profile Where name = 'Data Migration' Limit 1].Id,'Email','Test');
            List<Account> lstAcc = [SELECT Id, SAP_Ext_Id__c FROM Account WHERE Id in :TestDataFactory.createAccounts()];
            system.debug(lstAcc);
            Contact cont =  new Contact(Firstname = 'Christine', Lastname = 'Landram', AccountId = lstAcc[0].id);
            INSERT cont;            
            List<Order> lstOrder = TestDataFactory.createOrdersWithSAPOrderNumber(lstAcc[0].Id);
    }
    
    static testMethod void testhandleInboundEmail() {
        List<Account> lstAcc = [SELECT Id, SAP_Ext_Id__c FROM Account limit 1];
        ContactUsCaseViaEmail obj= new ContactUsCaseViaEmail();
        List<string> emails = new List<string>{'test3@nestle.com','test5@nestle.com'};
            Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Contact Us - Online Order ID 5359439021 - Order Support';
        email.HtmlBody = '<p><span style="font-size:13.5pt;font-family:ACaslonPro-Regular;color:#00203B">which you can see by the following' 
            +'<a href="https://boservices.nestlecoffeepartnerssl.com/magentoadmin/amasty_customform/answer/edit/id/36582/key/e8f2268269f192b803ab7c0d5b38b467564c1c1050b3ce7873d8b9d285c04f82/">' 
            +'link</a>.<o:p></o:p></span></p>' 
            +'<p><span style="font-size:13.5pt;font-family:ACaslonPro-Regular;color:#00203B">Submitted Data:<o:p></o:p></span></p>' + ' \n'
            +'<table class="MsoNormalTable" border="0" cellspacing="0" cellpadding="0" style="border-collapse:collapse">' 
            +'<tbody>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Your Name<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Yogita Pitla<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Your Company Name<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Sodexo Rosemount Chanhassen<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Your Email Address<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">yogita.pitla@test.com<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>'                  
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Your Phone Number<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular">7001364087<span style="color:#333333"><o:p></o:p></span></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Account Number<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">12340<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Help Topic<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">Account Support<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td width="50%" valign="top" style="width:50.0%;padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular;color:#333333">How Can We Help?<o:p></o:p></span></p>' + ' \n' 
            +'</td>' 
            +'<td valign="top" style="padding:4.2pt 4.2pt 15.0pt 4.2pt">' 
            +'<p class="MsoNormal"><span style="font-size:10.5pt;font-family:ACaslonPro-Regular">Test Email with Help Topic as Order Support<span style="color:#333333"><o:p></o:p></span></span></p>' + ' \n' 
            +'</td>' 
            +'</tr>'     
            +'</tbody>' 
            +'</table>' 
            +'</td>' 
            +'</tr>' 
            +'</tbody>' 
            +'</table>' 
            +'</td>' 
            +'</tr>' 
            +'</tbody>' 
            +'</table>' 
            +'</div>' 
            +'</td>' 
            +'</tr>' 
            +'<tr>' 
            +'<td valign="top" style="padding:.75pt .75pt .75pt .75pt">' 
            +'<div align="center">' 
            +'<table class="MsoNormalTable" border="0" cellspacing="0" cellpadding="0" width="600" style="width:450.0pt;background:#E5E8EB;border-collapse:collapse">' 
            +'<tbody>' 
            +'<tr>'            
            +'<span style="font-size:13.5pt;font-family:DIN-LightAlternate;color:#00203B">EXPLORE<o:p></o:p></span></p>' + ' \n';
        envelope.fromAddress = 'test@nestle.com';
        email.toAddresses = emails;
        email.fromAddress = 'test2@nestle.com';
        Messaging.InboundEmail.TextAttachment tAttachment = new Messaging.InboundEmail.TextAttachment();
        tAttachment.Filename = 'test.pdf';
        tAttachment.body = 'my attachment text';
        email.textAttachments = new Messaging.inboundEmail.TextAttachment[] { tAttachment }; 
            Messaging.InboundEmail.BinaryAttachment binaryAttachment = new Messaging.InboundEmail.BinaryAttachment();
        binaryAttachment.Filename = 'test.pdf';
        binaryAttachment.body = blob.valueOf('my attachment text');
        email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] { binaryattachment };  
            Messaging.InboundEmailResult result = obj.handleInboundEmail(email, envelope);
        System.debug([Select Id,Exception_Message__c from Exception_Log__c limit 1]);
        Assert.areEqual(true,result.success);
        Assert.areEqual(1 , [Select Id from Case limit 1].size());
    }
    
    static testMethod void testhandleInboundNegativeTest() {
        List<Account> lstAcc = [SELECT Id, SAP_Ext_Id__c FROM Account limit 1];
        ContactUsCaseViaEmail obj= new ContactUsCaseViaEmail();
        List<string> emails = new List<string>{'test3@nestle.com','test5@nestle.com'};
            Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Contact Us - Online Order ID 5359439021 - Order Support';
        email.HtmlBody = '<p><span style="font-size:13.5pt;font-family:ACaslonPro-Regular;color:#00203B">which you can see by the following' 
            +'<a href="https://boservices.nestlecoffeepartnerssl.com/magentoadmin/amasty_customform/answer/edit/id/36582/key/e8f2268269f192b803ab7c0d5b38b467564c1c1050b3ce7873d8b9d285c04f82/">' 
            +'link</a>.<o:p></o:p></span></p>' 
            +'<p><span style="font-size:13.5pt;font-family:ACaslonPro-Regular;color:#00203B">Submitter Data:<o:p></o:p></span></p>' + ' \n'                     
            +'<span style="font-size:13.5pt;font-family:DIN-LightAlternate;color:#00203B">EXPLORE<o:p></o:p></span></p>' + ' \n';
        envelope.fromAddress = 'test@nestle.com';
        email.toAddresses = emails;
        email.fromAddress = 'test2@nestle.com';
        Messaging.InboundEmailResult result = obj.handleInboundEmail(email, envelope);
        Assert.areEqual(false,result.success);
        Assert.areEqual(1 , [Select Id from Exception_Log__c limit 1].size());
    }
}