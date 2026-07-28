/**
* Class Name: EquipmentServiceCaseViaEmail
* Created By:Cognizant
* Requirement/Project Name:Release 2 Sprint 3: Azure 1456679 (Jan 10, 2024)
* Description:Created a email service which will invoke this class and base on the business logic case will be created.
*/
/* Parsing technique has been changed as part of INC20568859*/
global without sharing class EquipmentServiceCaseViaEmail implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email,Messaging.InboundEnvelope env){
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        String startString = System.Label.Equipment_Service_Request_Start_Text;
        String endString = System.Label.Equipment_Service_Request_End_Text;                                                     
        try {
            //Parse received email
            if(email.subject.contains(System.Label.Cancellation)){
                String caseNumber = NCPConstants.BLANK_SPACE;
                for(String str : email.subject.splitByCharacterType()){
                    if(str.isNumeric()){
                        caseNumber = str;
                    }
                }
                if(String.isNotBlank(caseNumber) && caseNumber != null){
                    if(!(cancleWORequest(caseNumber) == NCPConstants.SUCCESSFULL)){
                        result.success = false;
                        Exception e;
                        e.setMessage(System.Label.HTML_format_not_correct);
                        HandleCustomException.logException(e, System.Label.External_Exception, System.Label.Equipment_Service_Request, email.subject.split(NCPConstants.HYPHEN)[1]);
                    }
                }
            } else {
                List<String> listString = getDescription(email,startString,endString);
                if(!listString.isEmpty()){
                    //Map case fields with parsed email body
                    Case caseObj = mapCaseDetails(listString);
                    //Mapping default values for new Case
                    caseObj.Subject = email.subject;
                    caseObj.Portal_Email_Source__c = email.HtmlBody;   
                    
                    //Insert Case Record
                    INSERT caseObj;
                    String attachementResult = addAttachement(email,caseObj.Id);
                    
                    result.success = true;
                } else {                
                    result.success = false;
                    Exception e;
                    e.setMessage(System.Label.HTML_format_not_correct);
                    HandleCustomException.logException(e, System.Label.External_Exception, System.Label.Equipment_Service_Request, email.subject);
                    //System.debug('Format is not correct. Please check the Format and search keyword'); 
                }
            }
        } catch (Exception e) {            
            result.success = false;
            HandleCustomException.logException(e, System.Label.External_Exception, System.Label.Equipment_Service_Request, System.Label.Equipment_Service_Request);
            //System.debug('The following exception has occurred: ' + e.getMessage());
        }
        return result;
    }
    
     /**
*  @name           getQueueID
*  @description    getQueueID  method helps in returning the queueId base on queue name
*  @param          queueName
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static Id getQueueID(String queueName){
        return [SELECT Id FROM Group WHERE Type = :NCPConstants.QUEUE AND Name =:queueName].Id;
    }
        
    /**
*  @name           getRecordTypeId
*  @description    getRecordTypeId method helps in returning the recordTypeId base on object and record Type name.
*  @param          sObjectName, recordtypeName
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static Id getRecordTypeId(String sObjectName, String recordTypeName){
        return Schema.getGlobalDescribe().get(sObjectName).getDescribe().getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();  
    }
    
     /**
*  @name           mapCaseDetails
*  @description    mapCaseDetails method helps in returning the case field mapping.
*  @param          List of String lstString
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static Case mapCaseDetails(list<String> lstString){
        String accountNo = null ;
        String contactName = null;
        String firstName = '';
        String lstName = '';
        String emailAddress = null;
        String serialNo = null;
        String assetModel = null;
        String manufacturer = null;
        Case caseObj = new Case();
        caseObj.OwnerId = getQueueID(System.Label.Equipment_Queue);
        caseobj.RecordTypeId = getRecordTypeId('Case', System.Label.Equipment_Service_Request);
        String caseDesc = 'Submitted Data -->';
        for( integer i=0;i<lstString.size();i++) {
            if(!String.isBlank(lstString[i])) {
                if(lstString[i].containsIgnoreCase(System.Label.Your_Name)) {
                  contactName = lstString[i].split(' and ')[1];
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
                } else if(lstString[i].containsIgnoreCase(System.Label.Account_Number)) {
                    accountNo = lstString[i].split(' and ')[1];
                    caseObj.EmailSapId__c = accountNo;
                } else if(lstString[i].containsIgnoreCase(System.Label.Company_Name)) {
                    caseObj.EmailAccountName__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Phone_Number)) {
                    caseObj.Phone__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Service_Address)) {
                    caseObj.Account_Address__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.State)) {
                    caseObj.State__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.City)) {
                    caseObj.City__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Zipcode)) {
                    caseObj.Zipcode__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Equipment_Location)) {
                   caseObj.Service_Address__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Equipment_Model)) {
                    assetModel = lstString[i].split(' and ')[1];
                    caseObj.Equipment_Model__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Serial_Number)) {
                    serialNo = lstString[i].split(' and ')[1];
                    caseObj.Equipment_Serial_No__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Equipment_Manufacturer)) {
                    manufacturer = lstString[i].split(' and ')[1];
                    if(manufacturer != 'Other') {
                        caseObj.Manufacturer_TA__c = lstString[i].split(' and ')[1];
                    } else {
                        caseObj.Manufacturer_TA__c = lstString[i+1].split(' and ')[1];
                    }                    
                } else if(lstString[i].containsIgnoreCase(System.Label.Maintenance_or_Malfunction)) {
                    caseObj.Reason = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Please_select_a_malfunction_issue)) {                    
                    caseObj.Malfunction_Issue__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Severity_of_Malfunction)) {
                    caseObj.Severity_of_Malfunction__c = lstString[i].split(' and ')[1];
                } 
                //Fix of NCPSL-22050
                else if(lstString[i].containsIgnoreCase(System.Label.Other_Malfunction_issue)) {
                    caseObj.Other_Malfunction_Issue__c = lstString[i].split(' and ')[1];
                }else if(lstString[i].split(' and ')[0].equalsIgnoreCase(System.Label.Please_select_a_maintenance_issue)) {                    
                    caseObj.Maintenance_Issue__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].split(' and ')[0].equalsIgnoreCase(System.Label.Other_Preventative_Maintenance_Issue)) {
                    caseObj.Other_Preventative_Maintenance_Issue__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Hours_of_Operation)) {
                    caseObj.Hours_of_Operation__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Other_Hours)) {
                    caseObj.Other_Hours__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Time_zone)) {
                    caseObj.Time_Zone__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase(System.Label.Special_Building_Access_Instructions)) {
                    caseObj.Special_Building_Access_Instructions__c = lstString[i].split(' and ')[1];
                } else if(lstString[i].containsIgnoreCase('Your Email Address')) {
                    caseObj.Confirmation_Email_Address__c = lstString[i].split(' and ')[1];
                    emailAddress = lstString[i].split(' and ')[1];
                }
                if((i+1) <= lstString.size()) {
                    caseDesc += '--' + lstString[i].split(' and ')[0] + ' : ' + lstString[i].split(' and ')[1] + '\n';
                }
                
            } 
            
        }
        caseObj.Description = caseDesc;
        
        if(accountNo != null && accountNo != '') {
            caseObj.AccountId = getAccountId(accountNo);
        }
        
        String contId = null;
        if(firstName != null && lstName != null && firstName != '' && lstName != '') {
            contId = getContactId(emailAddress,firstName, lstName,caseObj.AccountId);
        }
        
        if(contId != null) {
            caseObj.ContactId = contId;
        } else if(lstName != null && lstName != '' && emailAddress != null && emailAddress != '' && caseObj.AccountId != null) {
            caseObj.ContactId = createNewContact(emailAddress,firstName, lstName,caseObj.AccountId); 
        }
        
        if(serialNo != null && serialNo != '') {
            caseObj.AssetId = getTradeAssetId(serialNo);
        }
        if(caseObj.Reason.containsIgnoreCase('Malfunction')){
            if(caseObj.Severity_of_Malfunction__c == 'Unable to brew any coffee at this address'){
                caseObj.Priority = 'Emergency';
            } else {
                caseObj.Priority = 'Urgent';
            }
        }
        system.debug('caseObj--'+caseObj);
        return caseObj;
    }
    
    
    /**
*  @name           getDescription
*  @description    getDescription method helps in concate the body from the email and update it in the Case description.
*  @param          email(Messaging.inboundEmail email received), startString, endString
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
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
                            lstString.add(String.join(cellValues, ' and '));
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
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static String addAttachement(Messaging.inboundEmail email,Id caseId) {
        //addEmail(email,caseId);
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
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static String getAccountId(String accountNo) {
        List<Account> listAccount = [SELECT Id,SAP_Ext_ID__c FROM Account WHERE SAP_Ext_ID__c = :accountNo];
        system.debug('listAccount'+listAccount);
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
*  @requirement    E2E Release 2 , Sprint 3: 1456679  
**/
    public static String getContactId(String email,String fstName, String lstName,String accId) {

        List<Contact> listContact = [SELECT Id, AccountId, Email FROM Contact 
                                     WHERE FirstName =:fstName AND LastName =:lstName 
                                     AND AccountId != null LIMIT 1];
        
        if(listContact.size()>0) {
            
            //If Contact Account is different from Case Account then check if contact has AccountContactRelation with Case Account.
            //If yes, then return ContactId. Else If not then create a AccountContactRelation with Case Account
            if(accId != null && accId != '' && listContact[0].AccountId != accId) {
                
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
*  @requirement    E2E Release 2 , Sprint 3: 1456679 
**/
    public static String createNewContact(String email, String fstname, String lstName, String accId) {
        Contact recordContact = new Contact();
        recordContact.Email = email;
        recordContact.FirstName = fstname;
        recordContact.LastName = lstName;
        recordContact.Created_by_Portal__c = true;
        if(AccId != null) {
            recordContact.AccountId = accId;  
        }
        INSERT recordContact;
        return recordContact.Id;
    }
    
    /**
*  @name           getTradeAssetId
*  @description    getTradeAssetId Method is used to find the Trade asset based on serialNo
*  @param          searialNo(Serial Number Recived from email)
*  @requirement    E2E Release 2 , Sprint 3: 1456679
**/
    public static String getTradeAssetId(String serialNo) {
        //System.debug('serialNo--'+serialNo);
        List<Asset> assetList = [SELECT Id FROM Asset WHERE (Manufacture_Serial_Number__c = :serialNo  
                                                                OR Nestle_Serial_Number__c = :serialNo OR SerialNumber = :serialNo) LIMIT 1];
        if(assetList.size()>0) {            
            return assetList[0].Id;
        } else {
            return null;
        }
    }

/**
*  @name           cancleWORequest
*  @description    cancleWORequest Method is to update Case related to WorkOrder in SF and send requets to BUNN on status change
*  @param          searialNo(Serial Number Recived from email)
*  @requirement    E2E Release 3 , Sprint 1: 1456679
**/
	public static string cancleWORequest(string caseNo) {
        if(String.isNotBlank(caseNo)){
            system.debug('caseNo-'+caseNo);
            List<Case> getCase = [SELECT id,Cancel_Status__c FROM CASE WHERE caseNumber = :caseNo];
            if(!getCase.isEmpty()){
                List<String> statusCheck = System.Label.CancelRequest_WO_Status.split(NCPConstants.COMMA);
                Boolean canWOCancled = [SELECT Status FROM WorkOrder 
                                        WHERE Case.CaseNumber = :caseNo 
                                        AND Status NOT IN :statusCheck limit 1].size()>0?false:true;
                if(canWOCancled){
                    getCase[0].Cancel_Status__c = System.Label.Requested_Status;
                    update getCase;
                }
            } else {
                return NCPConstants.CASE_NOT_PRESENT;
            }           
        }
        return NCPConstants.SUCCESSFULL;
    }
}