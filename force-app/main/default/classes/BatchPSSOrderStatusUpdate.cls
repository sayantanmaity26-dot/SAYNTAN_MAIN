global class BatchPSSOrderStatusUpdate implements Database.Batchable<sObject>,database.stateful {
    
    public List<Order> orderList= new List<Order>();
    public Map<Id,String> ordWthProduct = new Map<Id,String>();
    public String UniquePO = '';
    // *********** NCPSL-18096 starts************ 
    public string orderDesc='';
     // *********** NCPSL-18096 ends************ 
    public List<String> userEmailAddress = new List<String>{UserInfo.getUserEmail()};
    public Id submittedRecTypeId = Schema.SObjectType.Order.getRecordTypeInfosByDeveloperName().get(NCPConstants.NCP_Order_Submitted).getRecordTypeId(); //updated as part of NCPSL-24844
    public OrgWideEmailAddress[] orgWideEmail = [Select Id From OrgWideEmailAddress 
                                                 Where DisplayName = 'US: NCP Salesforce Admin'];
    
    
    public BatchPSSOrderStatusUpdate(List<Order> orderLst,Map<Id,String> orderWthProd,String UniqPO,string orderDesc){
        this.orderList = orderLst;     
        this.ordWthProduct = orderWthProd;
        this.UniquePO = UniqPO;
         // *********** NCPSL-18096 starts************ 
         this.orderDesc=orderDesc;
         // *********** NCPSL-18096 ends************ 
    }
    
    global List<Order> start(Database.BatchableContext BC){ 
        for(Order tempOrd :orderList)
        {
            if(ordWthProduct.containsKey(tempOrd.Id)) {
                tempOrd.Status = NCPConstants.Submit_Order; // updated as part of NCPSL-24844
                tempOrd.RecordTypeId = submittedRecTypeId;
            }
        }
        return orderList;
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        update scope;
    }
    global void finish(Database.BatchableContext BC){
        String defaultSubject = System.Label.PSS_Order_Created_Subject; //Updated to Custom Label for NCPSL-24844
        String defaultMailBody = 'Hi,<br/><br/>' + System.Label.PSS_Order_Created_Body; //Updated to Custom Label for NCPSL-24844
        String templateName = System.Label.PSS_Order_Completion_Template; //Updated to Custom Label for NCPSL-24844
        EmailTemplate emailtmpId =[SELECT Id,HtmlValue,Name,Subject FROM EmailTemplate 
                                   WHERE Name =:templateName]; 
        String htmlbodyTemplate = emailtmpId.HtmlValue;
        
         // *********** NCPSL-23092 starts************ 
        //String reportId = [Select id from report where name =:label.PSS_report_Name].id;
        List<Report> reports = [SELECT Id FROM Report WHERE Name = :Label.PSS_report_Name Limit 1];
        String reportId = (reports.isEmpty()) ? null : reports[0].Id;
        String ReportUrl = URL.getOrgDomainURL().toExternalForm()+'/lightning/r/Report/'+reportId+'/view?queryScope=userFolders';
        htmlbodyTemplate= htmlbodyTemplate.replace('{ReportLink}',ReportUrl);
         // *********** NCPSL-23092 ends************

         // *********** NCPSL-18096 starts************ 
        
        if(!String.isEmpty(this.orderDesc))
            htmlbodyTemplate= htmlbodyTemplate.replace('{UniqueOrderDesc}',this.orderDesc);
        else
            htmlbodyTemplate= htmlbodyTemplate.replace('{UniqueOrderDesc}',' ');
            String templateSubject = emailtmpId.Subject;
     // *********** NCPSL-18096 ends************
        
        try{
            if(emailtmpId!= Null){
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                if(orgWideEmail.size()>0){
                    mail.setOrgWideEmailAddressId(orgWideEmail.get(0).Id);
                }
                mail.setToAddresses(userEmailAddress);
                //mail.setTemplateId(emailtmpId.Id);
                //mail.setTargetObjectId(UserInfo.getUserId());
                mail.setSubject(templateSubject);                
                mail.setSaveAsActivity(false);
                mail.setHtmlBody(htmlbodyTemplate);
                Messaging.sendEmail(new Messaging.Email[] { mail });
                
            }else{
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                if(orgWideEmail.size()>0){
                    mail.setOrgWideEmailAddressId(orgWideEmail.get(0).Id);
                }
                mail.setToAddresses(userEmailAddress);
                mail.setSubject(defaultSubject);
                mail.setSaveAsActivity(false);
                mail.setHtmlBody(defaultMailBody);                
                Messaging.sendEmail(new Messaging.Email[] { mail });                
            }
            
        }catch(Exception e){
            System.debug('An unexpected error has occurred at the time of mail sending : ' + e.getMessage());
        }
    }
    
}