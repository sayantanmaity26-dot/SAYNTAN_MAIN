/**
* Class Name: ActivateSiteReadiness
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Apex class purpose to send email.
*/
public without sharing class ActivateSiteReadiness {  
    @InvocableMethod(label='Activate Site Readiness' description = 'Activate Site Readiness InvocableMethod')
    public static void activateController(List<List<String>> flowParaMeter){
        //Initialized the List variable to capture the value.
        List<String> flowInputs = flowParaMeter[0];
        List<String> toAddress = new List<String>();
        List<String> ccAddress = new List<String>();
        List<String> withoutccAddress = new List<String>();
        List<String> withouttoAddress = new List<String>();
        String recName,accSapId,sub;
        Id recId;
        Set<Id> quotesIdList = new Set<Id>();
        List<Id> quotesIds = new List<Id>();
        Map<Id, Boolean> quoteList = new Map<Id, Boolean>();
        List<Quote> quoteUpdateLst = new List<Quote>();

        for(integer i =0 ; i<flowInputs.size()-6;i++){
            quotesIdList.add(flowInputs[i]);
        }
   
        List<QuoteDocument> lstQuoteDoc = [SELECT Id,QuoteId FROM QuoteDocument where quoteId IN :quotesIdList];
        List<Quote> quotlst = [SELECT Id,Synced_with_Portal__c,Validation_Bypass__c,Status from Quote where Id IN :quotesIdList];
        
        for(Quote q : quotlst){
            q.Synced_with_Portal__c = true;
            q.Status = 'Presented';
            q.Validation_Bypass__c = q.Validation_Bypass__c ? false: true;
            quoteUpdateLst.add(q);
        }
        for(QuoteDocument d :lstQuoteDoc ){ 
            if(!quoteList.containskey(d.QuoteId)){
                quoteList.put(d.QuoteId,true);
            }  
        }
        for(Id a:quotesIdList){
            if(!quoteList.containskey(a)){
                quotesIds.add(a);
            }    
        }
        
        recName=flowInputs[flowInputs.size()-6];
        accSapId=flowInputs[flowInputs.size()-2];
        sub=flowInputs[flowInputs.size()-3];
        recId = flowInputs[flowInputs.size()-1];
        toAddress = flowInputs[flowInputs.size()-5].split(',');
        ccAddress = flowInputs[flowInputs.size()-4].split(',');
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
        ActivateSiteReadiness.MailSend(recName,accSapId,sub,withouttoAddress,withoutccAddress,recId);
        ActivateSiteReadiness.QuoteCreate(quotesIds);
        update quoteUpdateLst;
    }
    Public static void MailSend(String name,String accSapId,String sub,List<String> toAddress , List<String> ccAddress,Id recId){
        EmailTemplate emailTemp = [Select id,HtmlValue,Subject from EmailTemplate Where Name = 'Activate Site Readiness SLR'];
        String htmlBody= emailTemp.HtmlValue;
        htmlbody = htmlbody.Replace('[Recipient.FirstName]',name);
        htmlbody = htmlbody.Replace('[Opportunity.SAP_ID_Apex__c]',accSapId);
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
    public static void QuoteCreate(List<Id> quoteIds){
        if(!quoteIds.IsEmpty()){
        QuotePdfGeneration itrObj = new QuotePdfGeneration(quoteIds);
        System.enqueueJob(itrObj);
        }
    }
}