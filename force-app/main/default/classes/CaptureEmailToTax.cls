/**
* Class Name: CaptureEmailToTax
* Created By:Cognizant
* Requirement/Project Name:Release 2 Sprint 1: AZDO-1453885
* Description:InboundEmailHandler class to capture Tax email communication back and forth between tax team and ISAR.
*/
public without sharing class CaptureEmailToTax implements Messaging.InboundEmailHandler {  
    public Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email,Messaging.InboundEnvelope env) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        List<Attachment> attachmentList = new List<Attachment>();
        EmailMessage emailMessage = new EmailMessage();  
        emailMessage.Status = '0';
        emailMessage.FromAddress = email.FromAddress;
        Integer startIndex = email.plainTextBody.indexOf(System.Label.TaxEmailEmailCaptureStart); 
        Integer endIndex = email.plainTextBody.indexOf(System.Label.TaxEmailEmailCaptureStartEnd);
        try{
        if(email.toAddresses.size() > 0){
            emailMessage.ToAddress = String.join(email.toAddresses, ';');
        } 
        if(email.ccAddresses != null && email.ccAddresses.size() > 0){
            emailMessage.CcAddress = String.join(email.ccAddresses, ';');
        }
        emailMessage.FromName = email.FromName; // from name  
        emailMessage.Subject = email.Subject; // email subject  
        emailMessage.TextBody = email.plainTextBody; // email body  
        emailMessage.RelatedToId = email.plainTextBody.substring(startIndex+25,endIndex);
        insert emailMessage;
        // Save attachments, if any
        if(email.textAttachments!=null) {
            for (Messaging.Inboundemail.TextAttachment tAttachment : email.textAttachments) {
                Attachment attachment = new Attachment();
                attachment.Name = tAttachment.fileName;
                attachment.ParentId = emailMessage.Id;
                attachment.Body = Blob.valueOf(tAttachment.body);
                attachmentList.add(attachment);
            }
        }
        
        //Save any Binary Attachment
        if(email.binaryAttachments!=null){
            for (Messaging.Inboundemail.BinaryAttachment bAttachment : email.binaryAttachments) {
                Attachment attachment = new Attachment();
                attachment.Name = bAttachment.fileName;
                attachment.ParentId = emailMessage.Id;
                attachment.Body = bAttachment.body;
                attachmentList.add(attachment);
            }
        }
        
        if(!attachmentList.isEmpty()){
            insert attachmentList;
        }
        }catch (Exception e) {
            HandleCustomException.logException( e, 'External Exception', 'Tax Email Communication','Not Found');
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        result.success = true;
        return result;
    }
}