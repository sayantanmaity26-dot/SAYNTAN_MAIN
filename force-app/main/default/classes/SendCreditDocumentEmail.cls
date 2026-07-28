/*
* Class Name: SendCreditDocumentEmail
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1
* Description:Apex class purpose to send email.
*/
public class SendCreditDocumentEmail {
    @InvocableMethod(label='Send Credit Document Email' description='Send Credit Email' category='Email')
    public static void SendEmailTax(List<List<String>> contentVersionIds) {
        System.debug(contentVersionIds);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
        List<String> ContentVersions = contentVersionIds[0];
        List<String> contentVer = new List<String>();
        List<String> withouttoAddress = new List<String>();
        List<String> CCaddress = new List<String>();
        try{
            for(Integer i = 0; i<ContentVersions.size()-3; i++){
                contentVer.add(ContentVersions[i]);
            }
            String subgect = ContentVersions[ContentVersions.size()-2];
            String bodyemail =ContentVersions[ContentVersions.size()-3];
            List<String> toaddress = ContentVersions[ContentVersions.size()-1].split('[;]+'); //Added as a Part of NCPSL-23861
            for(String s:toaddress){
                if(!String.IsBlank(s)){
                    withouttoAddress.add(s.trim()); //Added as a Part of NCPSL-23861
                }
            }
            CCaddress.add(System.Label.TaxEmailCCAddress);
            mail.setCcAddresses(CCaddress);//Set CCAddress.
            mail.setUseSignature(false);//Set Signature.
            mail.setToAddresses(withouttoAddress);//Set To Email Address.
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
            HandleCustomException.logException( e, 'Internal Exception', 'Credit Email Sent',ContentVersions[0]);
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
}