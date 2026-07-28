@isTest
public class QaSurveyExportCCTest{
    public static string accType='Onboarding in Process';
    
    static testMethod void testMethodForcreatePdf() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account1' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        Venue__c ven=new Venue__c();
        ven.Inactive__c=false;
        ven.Name='Demo Ven1';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        QA_Survey__c testQA= new QA_Survey__c();
        testQA.Date_of_Visit__c=system.today();
        testQA.Venue__c=ven.Id;
        testQA.Account_Name__c=testAccount.Id; 
        
        insert testQA;
        
        Test.startTest();
        QASurveyExportCC.createPdf(testQA.Id);
        System.assertEquals(null,QASurveyExportCC.createPdf(testQA.Id));
        Test.stopTest();
    }
    
    static testMethod void testMethodForBuildFile() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account1' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        Venue__c ven=new Venue__c();
        ven.Inactive__c=false;
        ven.Name='Demo Ven1';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        QA_Survey__c testQA= new QA_Survey__c();
        testQA.Date_of_Visit__c=system.today();
        testQA.Venue__c=ven.Id;
        testQA.Account_Name__c=testAccount.Id; 
        
        insert testQA;         
        
        Id testQAID=Id.valueOf( String.escapeSingleQuotes(testQA.Id) );
        
        Test.startTest();
        QASurveyExportCC.getUrl();
        QASurveyExportCC.buildFile(testQA.Id);       
        QASurveyExportCC.countFiles(testQA.Id);
        System.assertEquals(0, QASurveyExportCC.countFiles(testQA.Id));
        Test.stopTest();
    }
    
}