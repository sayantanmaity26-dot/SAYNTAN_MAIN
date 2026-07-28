/**
* Class Name: SyncWithPortalQuote
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Apex class purpose to send email.
*/
public without sharing class SyncWithPortalQuote {
    @InvocableMethod(label='Sycn With Portal' description = 'Send Sync With Portal Email')
    public static void sendSyncWithPortalQuote(List<List<String>> flowParaMeter){
        //Initialized the List variable to capture the value.
        List<String> flowInputs = flowParaMeter[0];
        List<String> toAddress = new List<String>();
        List<String> ccAddress = new List<String>();
        List<String> withoutccAddress = new List<String>();
        List<String> withouttoAddress = new List<String>();
        List<Id> quoteidlist = new List<Id>();
        String recName,sub;
        Id recId,quoteId;
        recName=flowInputs[flowInputs.size()-6];
        sub=flowInputs[flowInputs.size()-4];
        recId = flowInputs[flowInputs.size()-2];
        toAddress = flowInputs[flowInputs.size()-5].split(',');
        ccAddress = flowInputs[flowInputs.size()-3].split(',');
        quoteId = flowInputs[flowInputs.size()-1];
        quoteidlist.add(quoteId);
        for(String s:ccAddress){
            if(!String.IsBlank(s)){
                withoutccAddress.add(s);
            }
        }
        for(String s:toAddress){
            if(!String.IsBlank(s)){
                withouttoAddress.add(s);
            }
        }
        SyncWithPortalQuote.MailSend(recName,sub,withouttoAddress,withoutccAddress,recId);
        SyncWithPortalQuote.QuoteCreate(quoteidlist);
    }
    Public static void MailSend(String name,String sub,List<String> toAddress , List<String> ccAddress,Id recId){
        EmailTemplate emailTemp = [Select id,HtmlValue,Subject from EmailTemplate Where Name = 'Approve Opening Quotes SLR'];
        String htmlBody= emailTemp.HtmlValue;
        htmlbody = htmlbody.Replace('[Recipient.FirstName]',name);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        /*if(orgWideEmail.size()>0){
            mail.setOrgWideEmailAddressId(orgWideEmail.get(0).Id);
        }*/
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
    // As PDF Is not Generated in Upper Env 
    public static void QuoteCreate(List<Id> quoteIds){
        if(!quoteIds.IsEmpty()){
        QuotePdfGeneration itrObj = new QuotePdfGeneration(quoteIds);
        System.enqueueJob(itrObj);
        }
    }
}