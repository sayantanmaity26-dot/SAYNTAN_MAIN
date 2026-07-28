/**
* Class Name: InvocableSendMail
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Apex class purpose to send email.
*/
public without sharing class InvocableSendMail {  
    @InvocableMethod(label='InvocableSend Mail Method' description = 'InvocableSend Mail Method')
    public static void flowMethod(List<List<String>> flowParaMeter){
        //Initialized the List variable to capture the value.
        List<String> flowInputs = flowParaMeter[0];
        List<String> toAddress = new List<String>();
        List<String> ccAddress = new List<String>();
        Set<String> recipientsIds = new Set<String>();
        Id recordId = flowInputs[0];
        String exp = System.Label.Preinstallation_Checklist_Signature ;
        String contentTitle,contentBody,recipientsId,NotificationTypeId,targetId;
        
        switch on flowInputs[1] {
            when 'Preinstallation Checklist Signature' { 
                string sWildCardText = '%' + System.Label.Preinstallation_Checklist_Signature + '%';
                List<EmailMessage> emailMessage = [SELECT EmailTemplateId,Id,ParentId,RelatedToId,Subject FROM EmailMessage where RelatedToId =:recordId and Subject LIKE : sWildCardText];
                if(emailMessage.IsEmpty()){
                    Opportunity record = [SELECT Id,Recipient_Email__c,Account_Name_Apex__c,SAP_ID_Apex__c,Recipient_Name__c from Opportunity where Id =:recordId LIMIT 1];
                    OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress Where DisplayName =:System.Label.Preinstallation_Checklist_Organization_Wide_Address];
                    if(record.Recipient_Email__c.split(',').IsEmpty()){
                        System.Debug(record.Recipient_Email__c);
                        toAddress.add(record.Recipient_Email__c);
                    }else{
                        System.Debug(record.Recipient_Email__c);
                      toAddress = record.Recipient_Email__c.split(',');  
                    }  
                    String EmailTemplate = System.Label.Preinstallation_Checklist_Signature;
                    InvocableSendMail.MailSend(EmailTemplate,toAddress,ccAddress,record.Id,orgWideEmail.get(0).Id,record.Recipient_Name__c,record.Account_Name_Apex__c,record.SAP_ID_Apex__c); 
                }       
            }
            when 'Customer Communication about Scheduled Installation and Training' { 
                string sWildCardText = '%' + System.Label.Customer_Communication_Installation_and_Training_Subject + '%';
                List<EmailMessage> emailMessage = [SELECT EmailTemplateId,Id,ParentId,RelatedToId,Subject FROM EmailMessage where RelatedToId =:recordId and Subject LIKE : sWildCardText];
                if(emailMessage.IsEmpty()){
                    Opportunity record = [SELECT Id,Recipient_Email__c,Account_Name_Apex__c,SAP_ID_Apex__c,Recipient_Name__c from Opportunity where Id =:recordId LIMIT 1];
                    OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress Where DisplayName =:System.Label.Preinstallation_Checklist_Organization_Wide_Address];
                    toAddress = record.Recipient_Email__c.split(',');
                    String EmailTemplate = System.Label.Customer_Communication_about_Scheduled;
                    InvocableSendMail.MailSend(EmailTemplate,toAddress,ccAddress,record.Id,orgWideEmail.get(0).Id,record.Recipient_Name__c,record.Account_Name_Apex__c,record.SAP_ID_Apex__c); 
                }       
            }
            when 'Upload Site Photo(s) | Nestlé Professional Solutions' { 
                string sWildCardText = '%' + System.Label.Update_Site_Photo_EmailTemplate + '%';
                List<EmailMessage> emailMessage = [SELECT EmailTemplateId,Id,ParentId,RelatedToId,Subject FROM EmailMessage where RelatedToId =:recordId and Subject LIKE : sWildCardText];
                if(emailMessage.IsEmpty()){
                     recipientsId = flowInputs[2];
                    if(!String.isEmpty(recipientsId)){
                        contentTitle=flowInputs[4];
                        contentBody=flowInputs[3];
                        NotificationTypeId=flowInputs[5];
                        targetId=flowInputs[0];
                        recipientsIds.add(recipientsId);
                        InvocableSendMail.notifyUsers(recipientsIds,targetId,contentTitle,contentBody,NotificationTypeId);
                    }
                    Opportunity record = [SELECT Id,Recipient_Email__c,Account_Name_Apex__c,SAP_ID_Apex__c,Recipient_Name__c from Opportunity where Id =:recordId LIMIT 1];
                    OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress Where DisplayName =:System.Label.Preinstallation_Checklist_Organization_Wide_Address];
                    toAddress = record.Recipient_Email__c.split(',');
                    String EmailTemplate = System.Label.Update_Site_Photo_EmailTemplate;
                    InvocableSendMail.MailSend(EmailTemplate,toAddress,ccAddress,record.Id,orgWideEmail.get(0).Id,record.Recipient_Name__c,record.Account_Name_Apex__c,record.SAP_ID_Apex__c); 
                }       
            }
            
        }
        
    }
    
    public static void notifyUsers(Set<String> recipientsIds, String targetId,String contentTitle,String contentBody,String NotificationTypeId){
        
        // Create a new custom notification
        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        notification.setTitle(contentTitle);
        notification.setBody(contentBody);

        // Set the notification type and target
        notification.setNotificationTypeId(NotificationTypeId);
        notification.setTargetId(targetId);
        // Actually send the notification
        notification.send(recipientsIds);
    }
    
    Public static void MailSend(String EmailTemplateName,List<String> toAddress , List<String> ccAddress,Id recId,Id orgWide,String firstName,String accName,String AccSapId){
        EmailTemplate emailTemp = [Select id,HtmlValue,Subject from EmailTemplate Where Name =:EmailTemplateName];
        String htmlBody = emailTemp.HtmlValue;
        String sub = emailTemp.Subject;
        sub = sub.Replace('[Opportunity.Account_Name_Apex__c]',accName);
        sub = sub.Replace('[Opportunity.SAP_ID_Apex__c]',AccSapId);
        htmlBody = htmlbody.Replace('[Recipient.FirstName]',firstName);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        if(orgWide != null){
            mail.setOrgWideEmailAddressId(orgWide);
        }
        mail.setSubject(sub);            
        mail.setHtmlBody(htmlBody);
        mail.setToAddresses(toAddress);
        If(!ccAddress.IsEmpty()){
            mail.setCcAddresses(ccAddress);
        }
        mail.setWhatId(recId);
        mail.setUseSignature(false);
        mail.setsaveasactivity(true);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
    }
}