/**
* Class Name: CreateCaseViaEmailTest
* Created By:Cognizant
* Requirement/Project Name:Release 6.1 Sprint 1: NCPSL-19729
* Description:Apex Test class for the CreateCaseViaEmail class.
*/

@isTest
private class CreateCaseViaEmailTest {
    
    @testSetup static void setup() {	  
        try{
            List<Account> lstAcc =  NCP_testUtilityClasses.createAccounts();
            Contact cont =  new Contact(Firstname = 'Christine', Lastname = 'Landram', 
                                        email = 'yogita.pitla@test.com', AccountId = lstAcc[0].id);
            insert cont;
        } catch(Exception e){
            System.debug('Exception'+e);
        }
    }
    
    static testMethod void testhandleInboundEmail() {
        CreateCaseViaEmail Obj = new CreateCaseViaEmail();
        List<string> emails = new List<string>{'test3@nestle.com','test5@nestle.com'};
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Operator Marketing Approval Submission-0004825876';
        email.HtmlBody = '<p style=margin-top: 0; margin-bottom: 10px; font-family: "ACaslonPro-Regular"; font-size: 18px; line-height: 1.22; color: #00203b;>which you can see by the following  <a href="https://r2.ddlnk.net/te/click/7LAR/98534923-8b3b-426d-9a62-e249ba719dbd?url=aHR0cHM6Ly9xYS5ib3NlcnZpY2VzLm5lc3RsZWNvZmZlZXBhcnRuZXJzc2wuY29tL21hZ2VudG9hZG1pbi9hbWFzdHlfY3VzdG9tZm9ybS9hbnN3ZXIvZWRpdC9pZC8xNjAwL2tleS9hZjFkNWZjN2Q5MjBjYzUyNDM5ZTA3Mzc1M2NiNjQ4MTYzNzdkMTc5MWJkZDMxYzdiMjM3MzAwZDhjZmYwOGVkLw%3D%3D&h=a07a2400276a4c2b98dd21933f2a45b4" style="text-decoration: none; color: #00203b;">link</a>.</p> '+'\n'
            +'<p style=margin-top: 0; margin-bottom: 10px; font-family: "ACaslonPro-Regular"; font-size: 18px; line-height: 1.22; color: #00203b;>Submitted Data:</p>'+'\n'
            +'<table cellpadding="7" style="border-collapse: collapse;"> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Contact Name</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Atit Patel</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Email</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>atit.patel@borngroup.com</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Company</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>West Coast Coffee Co Inc West Coast</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Account number</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>0004825876</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Request type</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Menu boards</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Where on the property will asset be used/distributed/displayed?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>How long will the asset be displayed on site?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>What is the size/dimensions of the asset(s)?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Relevant links</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Upload files</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Screenshot_2023-09-15_at_2.49.25_PM_7.png</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Additional comments</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Comment \n Thank you just validating that data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Please check the box below to certify you have read the logo, menu, and mobile ordering requirements</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>I have read the requirements</td>'+'\n'
            +'</tr> <tr>'+'\n';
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
        Messaging.InboundEmailResult result = Obj.handleInboundEmail(email, envelope);
        System.assertEquals( result.success,true);
    }
    
    static testMethod void testhandleInboundWhenContactAccountPresentEmail() {
        Account acc = [SELECT id,SAP_Ext_Id__c from Account LIMIT 1];
        acc.SAP_Ext_Id__c = '0004825876';
        update acc;
        CreateCaseViaEmail Obj = new CreateCaseViaEmail();
        List<string> emails = new List<string>{'test3@nestle.com','test5@nestle.com'};
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        email.subject = 'Operator Marketing Approval Submission-0004825876';
        email.HtmlBody = '<p style=margin-top: 0; margin-bottom: 10px; font-family: "ACaslonPro-Regular"; font-size: 18px; line-height: 1.22; color: #00203b;>which you can see by the following  <a href="https://r2.ddlnk.net/te/click/7LAR/98534923-8b3b-426d-9a62-e249ba719dbd?url=aHR0cHM6Ly9xYS5ib3NlcnZpY2VzLm5lc3RsZWNvZmZlZXBhcnRuZXJzc2wuY29tL21hZ2VudG9hZG1pbi9hbWFzdHlfY3VzdG9tZm9ybS9hbnN3ZXIvZWRpdC9pZC8xNjAwL2tleS9hZjFkNWZjN2Q5MjBjYzUyNDM5ZTA3Mzc1M2NiNjQ4MTYzNzdkMTc5MWJkZDMxYzdiMjM3MzAwZDhjZmYwOGVkLw%3D%3D&h=a07a2400276a4c2b98dd21933f2a45b4" style="text-decoration: none; color: #00203b;">link</a>.</p> '+'\n'
            +'<p style=margin-top: 0; margin-bottom: 10px; font-family: "ACaslonPro-Regular"; font-size: 18px; line-height: 1.22; color: #00203b;>Submitted Data:</p>'+'\n'
            +'<table cellpadding="7" style="border-collapse: collapse;"> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Contact Name</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Christine Landram</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Email</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>yogita.pitla@test.com</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Company</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>West Coast Coffee Co Inc West Coast</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Account number</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>0004825876</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Request type</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Menu boards</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Where on the property will asset be used/distributed/displayed?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>How long will the asset be displayed on site?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>What is the size/dimensions of the asset(s)?</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Relevant links</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Test Data</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Upload files</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>Screenshot_2023-09-15_at_2.49.25_PM_7.png</td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Additional comments</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;><span>Test Comment</span>'+ '\n' + '\n' +'<span>Thank you just validating that data</span></td>'+'\n'
            +'</tr> <tr>'+'\n'
            +'</tr> <tr>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px; width: 50%;>Please check the box below to certify you have read the logo, menu, and mobile ordering requirements</td>'+'\n'
            +'<td style=font-family: "ACaslonPro-Regular","Helvetica Neue",Helvetica,Arial,sans-serif; vertical-align: top; padding-bottom: 20px;>I have read the requirements</td>'+'\n'
            +'</tr> <tr>'+'\n';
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
        Messaging.InboundEmailResult result = Obj.handleInboundEmail(email, envelope);
        System.assertEquals( result.success,true);
    }
}