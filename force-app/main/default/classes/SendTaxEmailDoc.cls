/**
* Class Name: SendTaxEmailDoc
* Created By:Cognizant
* Requirement/Project Name:Release 2 Sprint 1: AZDO-1453885
* Description:Apex class purpose to send email.
*/
public without sharing class SendTaxEmailDoc {
    @InvocableMethod(label='Send Tax Document Email' description='Send Tax Email' category='Email')
    public static void SendEmailTax(List<List<String>> contentVersIds) {
        System.debug(contentVersIds);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
        List<String> ContentVersions = contentVersIds[0];
        List<String> contentVer = new List<String>();
        List<String> CCaddress = new List<String>();
        try{
            for(Integer i = 0; i<ContentVersions.size()-4; i++){
                contentVer.add(ContentVersions[i]);
            }
            String subgect = ContentVersions[ContentVersions.size()-3];
            String bodyemail =ContentVersions[ContentVersions.size()-4];
            List<String> toaddress = ContentVersions[ContentVersions.size()-2].split(',');  
            CCaddress.add(System.Label.TaxEmailCCAddress);
            if(ContentVersions[ContentVersions.size()-1].contains('Yes')){
                CCaddress.add(UserInfo.getUserEmail());
            }
            mail.setCcAddresses(CCaddress);//Set CCAddress.
            mail.setUseSignature(false);//Set Signature.
            mail.setToAddresses(toaddress);//Set To Email Address.
            mail.setSubject(subgect);//Set Subject.
            mail.setPlainTextBody(bodyemail);//Set Body.
            if(!contentVer.Isempty()){
                List<ContentVersion> contList = new List<ContentVersion>();
                for(ContentVersion cversion : [SELECT title,PathOnClient, FileType,versiondata FROM contentversion WHERE Id IN :contentVer])
                {
                    blob WOCFbody = cversion.versiondata;
                    system.debug('body : '+WOCFbody+'-----------'+cversion.title);
                    Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
                    efa.setFileName(cversion.title+'.'+cversion.FileType);
                    efa.setBody(WOCFbody);
                    fileAttachments.add(efa); 
                }
                for(ContentVersion cversion : [SELECT Tax_Email_Sent__c,Id FROM contentversion WHERE Id IN :contentVer])
                {
                    cversion.Tax_Email_Sent__c = true;
                    contList.add(cversion); 
                }
                update contList;
                mail.setFileAttachments(fileAttachments);
            }
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
        }catch (Exception e) {
            HandleCustomException.logException( e, 'Internal Exception', 'Tax Email Sent',ContentVersions[0]);
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
}