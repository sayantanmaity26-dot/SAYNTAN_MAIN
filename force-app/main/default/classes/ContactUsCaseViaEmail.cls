/**
* Class Name: ContactUsCaseViaEmail
* Created By:Cognizant
* Requirement/Project Name:Release 4 Sprint 7: Azure 1513674 (Mar 27, 2024)
* Description:Created a email service which will invoke this class and base on the business logic case will be created for Contact Us Form
*/
/* Parsing technique has been changed as part of INC20568859*/
global without sharing class ContactUsCaseViaEmail implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email,Messaging.InboundEnvelope env){
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        String startString = NCPConstants.ContactUs_Start_Text;
        String endString = NCPConstants.ContactUs_End_Text;                                                     
        try {
            List<String> listString = getDescription(email,startString,endString);
            if(!listString.isEmpty()){
                //Map case fields with parsed email body
                Case caseObj = mapCaseDetails(listString);
                //Mapping default values for new Case
                caseObj.Subject = email.subject;                    
                //Insert Case Record
                INSERT caseObj;
                String attachementResult = addAttachement(email,caseObj.Id);                    
                result.success = true;
            } else {                
                result.success = false;
                Exception e;
                e.setMessage(System.Label.HTML_format_not_correct);
                HandleCustomException.logException(e, System.Label.External_Exception, NCPConstants.PORTAL_CONTACTUS, email.subject);
            }
        } catch (Exception e) {            
            result.success = false;
            HandleCustomException.logException(e, System.Label.External_Exception, NCPConstants.PORTAL_CONTACTUS, NCPConstants.PORTAL_CONTACTUS);
        }
        return result;
    }
    
    /**
*  @name           getQueueID
*  @description    getQueueID  method helps in returning the queueId base on queue name
*  @param          queueName
*  @requirement    E2E Release 4 , Sprint 7: 1513674 
**/
    public static Id getOwnerID(String accountId,String reason){
        String QueueName;
        if(reason.containsIgnoreCase(NCPConstants.REASON_ORDER_SUPPORT) || reason.containsIgnoreCase(NCPConstants.REASON_PRODUCT_QUESTIONS)){
            QueueName = NCPConstants.CSA_QUEUE;
        } else if(reason.containsIgnoreCase(NCPConstants.REASON_ACCOUNT_SUPPORT)){
            // commented as per the story number NCPSL-23717
            /*
            if(accountId != null){
                List<AccountTeamMember> isarId = [SELECT Id,userId FROM AccountTeamMember 
                                                  WHERE TeamMemberRole = :NCPConstants.ISAR AND accountId = :accountId
                                                  AND user.IsActive = true LIMIT 1];
                if(!isarId.isEmpty()){
                    return isarId[0].userId;
                } else {
                    QueueName = NCPConstants.BA_QUEUE;
                }
            } else {
                QueueName = NCPConstants.BA_QUEUE;
            }
		*/
		QueueName = NCPConstants.CSA_QUEUE; // Updated as per the story number NCPSL-23717
        }
        return [SELECT Id FROM Group WHERE Type = :NCPConstants.QUEUE AND Name = :QueueName LIMIT 1].Id;
    }
    
    /**
*  @name           getRecordTypeId
*  @description    getRecordTypeId method helps in returning the recordTypeId base on object and record Type name.
*  @param          sObjectName, recordtypeName
*  @requirement    E2E Release 4 , Sprint 7: 1513674 
**/
    public static Id getRecordTypeId(String sObjectName, String recordTypeName){
        return Schema.getGlobalDescribe().get(sObjectName).getDescribe().getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();  
    }
    
    /**
*  @name           mapCaseDetails
*  @description    mapCaseDetails method helps in returning the case field mapping.
*  @param          List of String lstString
*  @requirement    E2E Release 4 , Sprint 7: 1513674 
**/
    public static Case mapCaseDetails(list<String> lstString){
        String accountNo = null ;
        String contactName = null;
        String firstName = NCPConstants.EMPTY_STRING;
        String lstName = NCPConstants.EMPTY_STRING;
        String emailAddress = null;
        String orderNo = null;
        String orderDate = null;
        
        Case caseObj = new Case();
        caseobj.RecordTypeId = getRecordTypeId(NCPConstants.CASE_OBJECT, NCPConstants.PORTAL_CONTACTUS);
        String caseDesc = 'Submitted Data ->' + NCPConstants.LINEBREAK;
        System.debug(lstString);
        for( integer i=0;i<lstString.size();i++) {
            if(!String.isBlank(lstString[i])) {
                if(lstString[i].containsIgnoreCase(System.Label.Your_Name)) {
                    contactName = lstString[i].split(' ; ')[1];
                    List<String> contactresult = contactName.split(' ');                    
                    if(contactresult.size() == 1) {
                        lstName = contactresult[0];
                    } else {
                        firstName = contactresult[0];
                        if(contactresult.size() > 2 ){
                            for(Integer t = 1; t<contactresult.size(); t++) {
                                lstName= lstName + contactresult[t] + ' ';
                            }
                        } else {
                            lstName= contactresult[1];
                        }
                    }
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Your_Email_Address)) {
                    emailAddress = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Account_Number)) {
                    accountNo = lstString[i].split(' ; ')[1];
                    caseObj.EmailSapId__c = accountNo;
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Your_Company_Name)) {
                    caseObj.EmailAccountName__c = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Your_Phone_Number)) {
                    caseObj.Phone__c = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Help_Topic)) {
                    caseObj.Reason = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Online_Order_ID)) {
                    orderNo = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.Order_Date)) {
                    orderDate  = lstString[i].split(' ; ')[1];
                } else if(lstString[i].containsIgnoreCase(NCPConstants.How_Can_We_Help)) {
                    caseObj.Description =  lstString[i].split(' ; ')[1];
                    // INC16112609  
                }
                if((i+1) <= lstString.size()) {
                    // INC16112609 fix 
                    caseDesc += '--' + lstString[i].split(' ; ')[0] + ' : ' + lstString[i].split(' ; ')[1] + NCPConstants.LINEBREAK;
                }
                
                // INC16112609 fix 
                
            } 
            
        }
        caseObj.Portal_Email_Source__c = caseDesc;
        
        if(accountNo != null && accountNo != NCPConstants.EMPTY_STRING) {
            caseObj.AccountId = getAccountId(accountNo);
        }        
        
        String contId = null;
        if(firstName != null && lstName != null && firstName != NCPConstants.EMPTY_STRING && lstName != NCPConstants.EMPTY_STRING) {
            contId = getContactId(emailAddress,firstName, lstName,caseObj.AccountId);
        }
        
        if(contId != null) {
            caseObj.ContactId = contId;
        } else if(lstName != null && lstName != NCPConstants.EMPTY_STRING && emailAddress != null && emailAddress != NCPConstants.EMPTY_STRING && caseObj.AccountId != null) {
            caseObj.ContactId = createNewContact(emailAddress,firstName, lstName,caseObj.AccountId,caseObj.Phone__c); 
        }
        
        if(orderNo != null && orderNo != NCPConstants.EMPTY_STRING && caseObj.AccountId != null) {
            caseObj.Order_Number__c = getOrderId(orderNo,orderDate,caseObj.AccountId);
        }
        
        if(caseObj.Reason != null){                   
            caseObj.OwnerId = getOwnerID(caseobj.AccountId,caseobj.Reason);
        }
        system.debug('caseObj--'+caseObj);
        return caseObj;
    }
    
    
    /**
*  @name           getDescription
*  @description    getDescription method helps in concate the body from the email and update it in the Case description.
*  @param          email(Messaging.inboundEmail email received), startString, endString
*  @requirement    E2E Release 4 , Sprint 7: 1513674  
**/
    public static List<String> getDescription(Messaging.inboundEmail email,String startString, String endString) {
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
        return lstString;
    }
    
    /**
*  @name           addAttachement
*  @description    getAttachement method helps in Adding the attachments reecived from email and link with the case record.
*  @param          email(Messaging.inboundEmail email received), caseId(created as part of the email request)
*  @requirement    E2E Release 4 , Sprint 7: 1513674 
**/
    public static String addAttachement(Messaging.inboundEmail email,Id caseId) {
        List<ContentVersion>cvList = new List<ContentVersion>();
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        
        if(email.textAttachments != null) {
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
            INSERT cvList;
            cvList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :cvList];
            for (ContentVersion cv : cvList) {
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId = cv.ContentDocumentId;
                cl.LinkedEntityId = caseId;
                cl.ShareType = 'V';
                cl.Visibility = 'AllUsers';
                cdlList.add(cl);
            }
            INSERT cdlList;
            return 'Sucesss';
        }
        return 'No Attachement';
    }
    
    /**
*  @name           getAccountId
*  @description    getAccountId Method is used to find the account based on SAPId
*  @param          Accountno(AccoutnId Recived from email)
*  @requirement    E2E Release 4 , Sprint 7: 1513674  
**/
    public static String getAccountId(String accountNo) {
        List<Account> listAccount = [SELECT Id,SAP_Ext_ID__c FROM Account WHERE SAP_Ext_ID__c = :String.valueOf(accountNo)];
        system.debug(listAccount);
        if(listAccount.size()>0) {
            return listAccount[0].Id;
        } else {
            return null;
        }
    }
    
    /**
*  @name           getContactId
*  @description    getContactId Method is used to find the contact based on email/firstname/lastname/accoutnid
*  @param          email(Email Recived from email),fstName(First Name Recived from email),lstName(Last Name Recived from email),accId(AccountId Recived from email)
*  @requirement    E2E Release 4 , Sprint 7: 1513674  
**/
    public static String getContactId(String email,String fstName, String lstName,String accId) {
        
        List<Contact> listContact = [SELECT Id, AccountId, Email FROM Contact 
                                     WHERE FirstName =:fstName AND LastName =:lstName 
                                     AND AccountId != null LIMIT 1];
        
        if(listContact.size()>0) {
            
            //If Contact Account is different from Case Account then check if contact has AccountContactRelation with Case Account.
            //If yes, then return ContactId. Else If not then create a AccountContactRelation with Case Account
            if(accId != null && accId != NCPConstants.EMPTY_STRING && listContact[0].AccountId != accId) {
                
                List<AccountContactRelation> listAccContRel = [SELECT Id,ContactId FROM AccountContactRelation 
                                                               WHERE AccountId = :accId AND ContactId = :listContact[0].Id];
                
                if(listAccContRel.isEmpty()) {
                    AccountContactRelation accContRelation = new AccountContactRelation(contactId = listContact[0].Id,AccountId = accId);
                    INSERT accContRelation;
                }
                
            }            
            //If contact email is empty then update the contact email.
            if(listContact[0].Email == null) {                
                listContact[0].Email = email;
                UPDATE listContact;
            }
            return listContact[0].Id;
            
        } else {
            return null;
        }
    }
    
    /**
*  @name           createNewContact
*  @description    createNewContact Method is used to create the contact base on the parameter recived from email.
*  @param          email(Email Recived from email),fstName(First Name Recived from email),lstName(Last Name Recived from email),accId(AccountId Recived from email)
*  @requirement    E2E Release 4 , Sprint 7: 1513674  
**/
    public static String createNewContact(String email, String fstname, String lstName, String accId, String phone) {
        Contact recordContact = new Contact();
        recordContact.Email = email;
        recordContact.FirstName = fstname;
        recordContact.LastName = lstName;
        recordContact.Created_by_Portal__c = true;
        recordContact.Phone = phone;
        if(AccId != null) {
            recordContact.AccountId = accId;  
        }
        INSERT recordContact;
        return recordContact.Id;
    }
    
    /**
*  @name           getOrderId
*  @description    getOrderId Method is used to find the Order based on orderNo
*  @param          OrderNo(Order Number/PO Number Recived from email)
*  @requirement    E2E Release 4 , Sprint 7: 1513674 
**/
    public static String getOrderId(String orderNo, string orderDate, String accId) {
        List<Order> orderList = [SELECT Id FROM Order WHERE (SAP_ext_Id__c= :orderNo or PONumber = :orderNo) and AccountId = :accId LIMIT 1];
        if(orderList.size()>0) {            
            return orderList[0].Id;
        } else {
            return null;
        }
    }
    
}