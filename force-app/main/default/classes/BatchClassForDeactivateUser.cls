/** Batch job to perform Deactivation of User who have not logged in from 90 days
*  @name       BatchClassForDeactivateUser
*  @author     Cognizant
*/
global class BatchClassForDeactivateUser implements Database.Batchable<sObject>,Database.Stateful{
    
    global List<Exception> errors = new List<Exception>();
    global List<String> byPassEmailRecipient = new List<String>();
    global List<String> exceptionLogRecipient = new List<String>();
    global List<String> userEmail = new List<String>();
    global List<User> userList = new List<User>();
    global Datetime DeactivationDate;
    global Integer mindays=Integer.valueOf(System.Label.MinimumLoginDays_DeactivationPolicy);
    global EmailTemplate emailTemplateName;
    global OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where DisplayName = 'US: NCP Salesforce Admin'];
    global String orgWideAddress = ''; 
    global List<Id> userSuccessId = new List<ID>();
    global Map<Id,String> userErrorId = new Map<ID,String>();
    /*global BatchClassForDeactivateUser() {

}*/
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        String query = '';
        String std= 'Standard';
        List<DeactivationUserSetting__mdt>  Deactivationvalues = [Select Excluded_Username__c from DeactivationUserSetting__mdt where Prevent_Deactivation__c= true];
        for(DeactivationUserSetting__mdt usrUsername:Deactivationvalues){
            byPassEmailRecipient.add(usrUsername.Excluded_Username__c);
        }
        exceptionLogRecipient = System.Label.ExceptionLogRecipient.split(',');
        
        
        Datetime currentDate = Datetime.now();
        
        DeactivationDate = currentDate.addDays(-mindays);
        if(!Test.isRunningTest())
            query = 'SELECT Email,CreatedDate,Id,IsActive,LastLoginDate,Name FROM User WHERE IsActive = true AND CreatedDate <=:DeactivationDate AND UserType =:std AND Username NOT IN:byPassEmailRecipient AND (LastLoginDate = null OR LastLoginDate <=:DeactivationDate)';
        else
            query = 'SELECT Email,CreatedDate,Id,IsActive,LastLoginDate,Name FROM User WHERE IsActive = true AND CreatedDate <=:DeactivationDate AND UserType =:std AND Username NOT IN:byPassEmailRecipient AND (LastLoginDate = null OR LastLoginDate <=:DeactivationDate) LIMIT 20';
        return Database.getQueryLocator(query);  
    }    
    global void execute(Database.BatchableContext BC, List<User> scope)
    {   
        System.debug('scope: '+scope);
        for(User s:scope)
        {
            User u =(User)s;
            userList.add(u);
        }
        
        if(userList.size() > 0)
        {
            for(User usr : userList)
            {
                usr.isActive = false;
            }
        }
        
        Database.SaveResult[] result = Database.update(userList, false);
        for(Integer i=0; i < result.size(); i++) {
            if(result.get(i).isSuccess()) {
                userSuccessId.add(userList.get(i).Id);
            } 
            else if(!result.get(i).isSuccess()) {
                Database.Error errors =  result.get(i).getErrors().get(0);
                userErrorId.put(userList.get(i).Id,errors.getMessage());
            }
        }
        System.debug('Sucess records: '+userSuccessId);
        System.debug('Error records: '+userErrorId); 
    }
    global void finish(Database.BatchableContext BC)
    {

        List<User> SuccessUserList = new List<User>();
        List<User> ErrorUserList = new List<User>();
        List<String> deactUser = new List<String>();
        
        if(!userSuccessId.isEmpty()){
            SuccessUserList = [Select Email from User where ID=:userSuccessId];
            System.debug('SuccessUserList: '+SuccessUserList);
            for(User us:SuccessUserList){
                deactUser.add(us.Email);
                
            }
            
            //For Testing purpose
            //deactUser.add('shreya.sn@cognizant.com');            
            
            emailTemplateName = [Select Id from EmailTemplate where DeveloperName = 'SuccessDeactivationTemplate'];
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(owea.size()>0){
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
            }
            mail.setBccAddresses(deactUser);
            mail.setTemplateId(emailTemplateName.Id);
            mail.setTargetObjectId(UserInfo.getUserId());
            mail.setSaveAsActivity(false);
            Messaging.sendEmail(new Messaging.Email[] { mail });
        }
        if(!userErrorId.isEmpty()){
            
            ErrorUserList = [Select Id,Name,Email from User where ID=:userErrorId.keySet()];
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(owea.size()>0){
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
            }
            mail.setToAddresses(exceptionLogRecipient);
            mail.setSubject(System.Label.Batch_Error_Subject); // Updated to Custom Label for NCPSL-24844 
            mail.setSaveAsActivity(false);
            mail.setHtmlBody('Hi Team,<br/>' + System.Label.Batch_Error_Body + '<br/>' +userErrorId +'<br/>'); // Updated to Custom Label for NCPSL-24844
            Messaging.sendEmail(new Messaging.Email[] { mail });
        } 
    }
}