/**
* Class Name: CreateCaseViaEmail
* Created By:Cognizant
* Requirement/Project Name:Release 6.1 Sprint 1: NCPSL-19729
* Description:Created a email service which will invoke this class and base on the business logic case will be created.
*/
/* Parsing technique has been changed as part of INC20568859*/
global without sharing class CreateCaseViaEmail implements Messaging.InboundEmailHandler {  
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email,Messaging.InboundEnvelope env) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        String startString = System.Label.MarketingRequest_Start_Text;
        String endString = System.Label.MarketingRequest_End_Text;                                                     
        try {
            List<String> listString = getDescription(email, startString, endString);
            if(!listString.isEmpty()){
                String Accountno = searchAccount(listString[2]);
                String firstName = '', lstName = '';
                List<String> contactresult = listString[1].split(' ');
                if(contactresult.size() == 1) {
                    lstName = contactresult[0];
                } else {
                    firstName = contactresult[0];
                    for(Integer t = 1; t<contactresult.size(); t++) {
                        lstName= lstName + contactresult[t] + ' ';
                    }
                    lstName = lstName.substring(0,lstName.length()-1);
                }
                String ContactId = searchContact(listString[1],firstName, lstName,Accountno);
                Case caseObj = new Case();
                caseObj.Description = listString[0];
                caseObj.OwnerId = getQueueID('Marketing Queue');
                caseobj.RecordTypeId = getRecordTypeId('Case','Marketing Request');
                caseObj.Type = listString[4];
                caseObj.Subject = email.subject;
                caseObj.EmailAccountName__c = listString[5] ;
                caseObj.EmailSapId__c = listString[2];
                caseObj.Portal_Email_Source__c = email.HtmlBody;
                if(Accountno !=null) {
                    caseObj.AccountId = Accountno; 
                }
                if(ContactId !=null) {
                    caseObj.ContactId = ContactId;
                } else {
                    caseObj.ContactId = createContact(listString[3],firstName, lstName,Accountno);
                }
                insert caseObj;
                String Attachementresult = addAttachement(email,caseObj.Id);
            } else {
                System.debug('Format Is not Correct Please check the Format and searc keyword'); 
            }
        } catch (Exception e) {
            //Added exception logging logic to store logs
            HandleCustomException.logException( e, 'External Exception', 'FS MarketingRequest', email.subject.split('-')[1]);
            
        }
        result.success = true;
        return result;
    }
    /* Method Name- getQueueID
*  Description - This method helps in returning the queueId base on queue name
*/
    public static Id getQueueID(String queueName) {
        return [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = :queueName].Id;
    }
    
    /* Method Name- getRecordTypeId
*  Description - This method helps in returning the recordTypeId base on object and record Type name.
*/
    public static Id getRecordTypeId(String sObjectName, String recordTypeName) {
        return Schema.getGlobalDescribe().get(sObjectName).getDescribe().getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();  
    }
    
    /* Method Name- getDescription
*  Description - This method helps in concate the body from the email and update it in the Case description.
*/
    public static List<String> getDescription(Messaging.inboundEmail email, String startString, String endString) {
        List<String> returnResult = new List<String>();
        String resultdesc = '';
        String contactName = '', accountNo = '', emailAddres = '', typeValue = '', companyName = '';
        String htmlstr = email.HtmlBody;
        Integer startIndex = !String.isBlank(startString) ? htmlstr.indexOf(startString) : 0;
        Integer endIndex = !String.isBlank(endString) ? htmlstr.indexOf(endString) : htmlstr.length();
        List<String> lstString = new List<String>() ;
        if (htmlstr.containsIgnoreCase('<table') && htmlstr.containsIgnoreCase('<tr') && htmlstr.containsIgnoreCase('<td')){
            if(startIndex !=-1 && endIndex !=-1){
                String relevantHtml = htmlstr.substring(startIndex,endIndex);
                List<String> rows = relevantHtml.split('(?i)<tr[^>]*>');
                
                for (String row : rows) {
                    if (row.containsIgnoreCase('</tr>')) {
                        String rowContent = row.substring(0, row.indexOfIgnoreCase('</tr>'));
                        List<String> cellValues = new List<String>();
                        
                        // Parse cells in the row
                        List<String> cells = rowContent.split('(?i)<td[^>]*>');
                        
                        for (String cell : cells) {
                            if (cell.containsIgnoreCase('</td>')) {
                                String cellContent = cell.substring(0, cell.indexOfIgnoreCase('</td>'));
                                
                                // Clean the cell content of HTML tags
                                cellContent = cellContent.replaceAll('<[^>]+>', '').trim();
                                
                                if (!String.isBlank(cellContent)) {
                                    cellValues.add(cellContent);
                                }
                            }
                        }
                        
                        // Add non-empty rows as concatenated strings or individual cells
                        if (!cellValues.isEmpty()) {
                            lstString.add(String.join(cellValues, ' ; '));
                        }
                    }
                }
            }    
            
        }
        integer i;
        resultdesc = 'Submitted data -->'+'\n';
        for(i=0;i<lstString.size();i++){
            if(!String.isBlank(lstString[i])) {
                if(lstString[i].containsIgnoreCase('Contact Name')) {
                    resultdesc += '--'+lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+'\n';
                    contactName = lstString[i].split(' ; ')[1];
                    
                } else if(lstString[i].containsIgnoreCase('Email')) {
                    resultdesc += '--'+lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+'\n';
                    emailAddres =lstString[i].split(' ; ')[1];
                    
                } else if(lstString[i].containsIgnoreCase('Account number')) {
                    resultdesc += '--'+lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+'\n';
                    accountNo = lstString[i].split(' ; ')[1];
                    
                } else if(lstString[i].containsIgnoreCase('Company')) {
                    resultdesc += '--' +lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+ '\n';
                    companyName=lstString[i].split(' ; ')[1];
                    
                } else if(lstString[i].containsIgnoreCase('Request type')) {
                    resultdesc += '--' +lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+ '\n';
                    typeValue = lstString[i].split(' ; ')[1];
                    
                } else {
                    if(lstString[i].containsIgnoreCase('Additional Comments')) {                        
                        String FullString = string.join(lstString,' ');
                        resultdesc += '--' +lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+ '\n';
                        Break;
                    } else if((i + 1) <= lstString.size()) {
                        resultdesc += '--'+lstString[i].split(' ; ')[0]+' : '+lstString[i].split(' ; ')[1]+'\n';                            
                    }
                    
                }
            } 
        }
        returnResult.add(resultdesc);
        returnResult.add(contactName);
        returnResult.add(accountNo);
        returnResult.add(emailAddres);
        returnResult.add(typeValue);
        returnResult.add(companyName);    
        
        return returnResult;
    }
    
    
    
    /* Method Name- addAttachement
*  Description - This method helps in Adding the attachments reecived from email and link with the case record.
*/
    public static String addAttachement(Messaging.inboundEmail email, Id caseId){
        //addEmail(email,caseId);
        List<ContentVersion>cvList = new List<ContentVersion>();
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        if(email.textAttachments != null)
        {
            for (Messaging.Inboundemail.TextAttachment tAttachment : email.textAttachments) {
                ContentVersion testContentInsert = new ContentVersion();
                testContentInsert.Title = tAttachment.fileName;
                testContentInsert.VersionData = Blob.valueOf(tAttachment.body);
                testContentInsert.PathOnClient = '/' + tAttachment.fileName ;
                cvList.add(testContentInsert);
            }
        }
        if(email.binaryAttachments != null) {
            for (Messaging.Inboundemail.BinaryAttachment bAttachment : email.binaryAttachments) {
                ContentVersion testContentInsert = new ContentVersion();
                testContentInsert.Title = bAttachment.fileName;
                testContentInsert.VersionData = bAttachment.body;
                testContentInsert.PathOnClient = '/' + bAttachment.fileName ;
                cvList.add(testContentInsert);
            }
        }
        if(!cvList.isEmpty()) {
            insert cvList;
            cvList = [SELECT id, ContentDocumentId FROM ContentVersion WHERE Id IN :cvList];
            for (ContentVersion cv : cvList) {
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId = cv.ContentDocumentId;
                cl.LinkedEntityId = caseId;
                cl.ShareType = 'V';
                cl.Visibility = 'AllUsers';
                cdlList.add(cl);
            }
            insert cdlList;
            return 'Sucesss';
        }
        return 'No Attachement';
    }
    /**
*  @name           searchAccount,searchContact,createContact
*  @description    searchAccount Method is used to find the account based on SAPId,
*                  searchContact Method is used to find the contact based on email/firstname/lastname/accoutnid
*                  createContact Method is used to create the contact base on the parameter recived from email.
*  @param          accountNo(AccoutnId Recived from email),email(Email Recived from email),fstName(First Name Recived from email),lstName(Last Name Recived from email),AccId(AccountId Recived from email)
*  @requirement    Release 6.1 , Sprint 1: NCPSL-19729 
*/
    public static String searchAccount(String accountNo){
        List<Account> listAccount = [SELECT Id FROM Account WHERE SAP_Ext_ID__c = :accountNo];
        if(!listAccount.isEmpty()){
            return listAccount[0].Id;
        }else{
            return null;
        }
    }
    public static String searchContact(String email, String fstName, String lstName, String accId) {
        List<Contact> listContact = [SELECT Id FROM Contact 
                                     WHERE Email = :email 
                                     AND FirstName = :fstName 
                                     AND LastName =:lstName 
                                     AND AccountId =:accId 
                                     LIMIT 1];
        if(!listContact.isEmpty()) {
            return listContact[0].Id;
        } else {
            return null;
        }
    }
    public static String createContact(String email, String fstname, String lstName, String accId) {
        Contact recordContact = new Contact();
        recordContact.Email = email;
        recordContact.FirstName = fstname;
        recordContact.LastName = lstName;
        recordContact.Created_by_Portal__c = true;
        if(accId != null) {
            recordContact.AccountId = accId;  
        }
        insert recordContact;
        return recordContact.Id;
    }
}