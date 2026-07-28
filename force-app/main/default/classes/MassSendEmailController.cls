public with sharing class MassSendEmailController {
 
    /*public static OrgWideEmailAddress[] orgWideEmail = [SELECT Id, DisplayName, Address FROM OrgWideEmailAddress 
                                                          WHERE DisplayName = 'US: NCP Pricing - Solutions Lab']; // Commented as per NCPSL 22339 */
 
    @InvocableMethod(label='Schedule C Email' description='Schedule C Email Action' category='All')
    public static void sendEmail(List<String> selectedId) {
        try {
            List<Related_Account__c> recordDetails = [SELECT Id, Broadliner_Customer_Number__c, Primary_Account__c,
                Primary_Account__r.Name, Primary_Account__r.SAP_Ext_Id__c, Primary_Account__r.Owner.Name,
                Primary_Account__r.Owner.Email, Primary_Account__r.Pricing_Notes__c, 
                Primary_Account__r.Pricing_Notes_Comments__c, toLabel(Primary_Account__r.Brands__c),
                Primary_Account__r.ShippingStreet, Primary_Account__r.ShippingCity,
                Primary_Account__r.ShippingState, Primary_Account__r.ShippingPostalCode,
                Related_Account__r.Name, Related_Account__r.SAP_Ext_Id__c, 
                Related_Account__r.Schedule_c_Contact__c
                FROM Related_Account__c WHERE Id IN :selectedId];
 
            if (recordDetails.isEmpty()) return;
 
            EmailTemplate emailTemp = [SELECT Id, HtmlValue, Subject FROM EmailTemplate WHERE Name = 'Schedule C Template'];
 
            // Get current user info (added as per NCPSL 22339)
            User currentUser = [SELECT Name, Email FROM User WHERE Id = :UserInfo.getUserId()];
 
            Related_Account__c rec = recordDetails[0];
            String htmlBody = emailTemp.HtmlValue;
 
            // Replace placeholders
            htmlBody = htmlBody.replace('[RelatedAccount.Name]', rec.Related_Account__r.Name);        
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.Name]', rec.Primary_Account__r.Name); 
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.Owner.Name]', rec.Primary_Account__r.Owner.Name);
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.SAP_Ext_ID__c]', rec.Primary_Account__r.SAP_Ext_ID__c);              
            htmlBody = htmlBody.replace('[RelatedAccount.Broadliner_Customer_Number__c]', rec.Broadliner_Customer_Number__c);              
            htmlBody = htmlBody.replace('[RelatedAccount.SAP_Ext_ID__c]', rec.Related_Account__r.SAP_Ext_ID__c);              
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.ShippingStreet]', rec.Primary_Account__r.ShippingStreet);             
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.ShippingCity]', rec.Primary_Account__r.ShippingCity);             
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.ShippingState]', rec.Primary_Account__r.ShippingState);             
            htmlBody = htmlBody.replace('[RelatedAccount.Primary_Account__r.ShippingPostalCode]', rec.Primary_Account__r.ShippingPostalCode);
            htmlBody = htmlBody.replace('BrandValue', rec.Primary_Account__r.Brands__c);
 
            if (!rec.Primary_Account__r.Pricing_Notes__c.contains('Other, Enter Pricing Notes Comments')) {
                htmlBody = htmlBody.replace('PricingNoteValidation', rec.Primary_Account__r.Pricing_Notes__c);     
            } else {
                htmlBody = htmlBody.replace('PricingNoteValidation', rec.Primary_Account__r.Pricing_Notes_Comments__c);     
            }
 
            // Replace signature placeholder (added as per NCPSL 22339)
            htmlBody = htmlBody.replace('[SenderSignature]', currentUser.Name);
 
            // Prepare recipients
            String[] recipientIdList = rec.Related_Account__r.Schedule_c_Contact__c != null
                ? rec.Related_Account__r.Schedule_c_Contact__c.split(';')
                : new String[0];
 
            List<String> ccAddresses = new List<String>();
            ccAddresses.add(rec.Primary_Account__r.Owner.Email);
 			ccAddresses.add(currentUser.Email); // Added current user to CC
            // ccAddresses.add(orgWideEmail[0].Address); // Commented as per NCPSL 22339
 
            String subject = rec.Primary_Account__r.Name + ' - ' + rec.Primary_Account__r.SAP_Ext_Id__c;
 
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
 
            /*if (orgWideEmail.size() > 0) {
                mail.setOrgWideEmailAddressId(orgWideEmail[0].Id);
            }*/ // Commented as per NCPSL 22339
 
            mail.setToAddresses(recipientIdList);
            mail.setCcAddresses(ccAddresses);
            mail.setSubject(subject);            
            mail.setHtmlBody(htmlBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
 
            // Log email with sender info (added as per NCPSL 22339)
            EmailMessage logEmail = createEmailLog(rec.Primary_Account__c,rec.Related_Account__r.Schedule_c_Contact__c,subject,htmlBody,currentUser.Name,currentUser.Email);
            insert logEmail;
 
        } catch (Exception e) {
            System.debug('Exception Issue: ' + e.getMessage());
        }
    }
 
    // Updated to accept senderName and senderEmail (as per NCPSL 22339)
    public static EmailMessage createEmailLog(Id recordId, String toAddress, String subject, String htmlBody, String senderName, String senderEmail) {
        EmailMessage emailMessage = new EmailMessage();
        emailMessage.Status = '3'; // Email was sent
        emailMessage.RelatedToId = recordId;
        // emailMessage.FromAddress = orgWideEmail[0].Address; // Commented as per NCPSL 22339
        // emailMessage.FromName = orgWideEmail[0].DisplayName; // Commented as per NCPSL 22339
        emailMessage.FromAddress = senderEmail; // from address // updated the sender from org wide 
        emailMessage.FromName = senderName;     // from name // updated the sender from From Name
        emailMessage.Subject = subject;
        emailMessage.HtmlBody = htmlBody;
        emailMessage.ToAddress = toAddress;
        return emailMessage;
    }
}