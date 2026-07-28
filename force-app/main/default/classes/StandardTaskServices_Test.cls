@isTest
public class StandardTaskServices_Test {
  public static final String TEST_TYPE='Update GPO';
  public static final String TASK_TYPE=  'Standard Task';
   		
    /*Check for Non Standard Task Account  Restriction*/
    @isTest
    static void checkForNonStandardTaskAccountRestriction(){
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        Id AccRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect').getRecordTypeId();
       	LstAcc[0].RecordTypeId=AccRTId;
        LstAcc[0].Account_Type__c ='Prospect';
        update LstAcc;
        
        Id recTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Update_Attribute').getRecordTypeId();
        
        List<Task> taskList = new List<Task>();
        Task nt=new Task();
        nt.RecordTypeId = recTypeId;
        nt.Type__c = TASK_TYPE;

        nt.Status='Open';
        nt.Priority='Medium';
        nt.ActivityDate=System.Today();
        nt.Subject='Other';
		nt.WhatId=LstAcc[0].Id;
    	
        taskList.add(nt);
        try{
            if(taskList!= null){
                insert taskList;
            }

        }
        Catch(Exception e){
			String emsg = e.getMessage();
			System.assert(emsg.contains(System.Label.Task_Trigger_Error_Label_For_Accounts));
        }
        
    }
    
    /*Check for Standard Task Order  Restriction */
    @isTest
    static void checkForStandardTaskOrderRestriction(){
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        
        
       Order ord = new Order(Name='Test Order88', status='Draft',EffectiveDate=System.Today(),type='TA_Retrieval',
                            EndDate=System.today()+6, AccountId=LstAcc[0].Id);
        insert ord;
        
        Id recTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
        
        List<Task> taskList = new List<Task>();
        Task nt=new Task();
        nt.RecordTypeId = recTypeId;
        nt.Type__c = TASK_TYPE;

        nt.Status='Open';
        nt.Priority='Medium';
        nt.ActivityDate=System.Today();
        nt.Subject='Other';
		nt.WhatId=ord.Id;
    	
        taskList.add(nt);
        try{
            if(taskList!= null){
                insert taskList;
            }

        }
        Catch(Exception e){
			String emsg = e.getMessage();
			System.assert(emsg.contains(System.Label.Standard_Task_Trigger_Error_Label));
        }
        
    }
    
    /*Check for Standard Task Objects Restriction */
    @isTest
    static void checkForStandardTaskObjectsRestriction(){
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        
        
       Order ord = new Order(Name='Test Order88', status='Draft',EffectiveDate=System.Today(),type='TA_Retrieval',
                            EndDate=System.today()+6, AccountId=LstAcc[0].Id);
        insert ord;
        
        List<Asset> daAssets = new List<Asset>();
        //create Asset Records for the test account 
        Asset a1 =new Asset();
        a1.AccountId=LstAcc[0].Id;
        a1.Nestle_Serial_Number__c='12345';
        a1.Manufacture_Serial_Number__c='1234';
        a1.InstallDate= System.today();
		a1.Name='Test LWC';
        a1.Position__c = 'Loan';
        daAssets.add(a1);
        insert daAssets;
        
        Id recTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Standard_Task').getRecordTypeId();
        
        List<Task> taskList = new List<Task>();
        Task nt=new Task();
        nt.RecordTypeId = recTypeId;
        nt.Type__c = TASK_TYPE;

        nt.Status='Open';
        nt.Priority='Medium';
        nt.ActivityDate=System.Today();
        nt.Subject='Other';
		nt.WhatId=LstAcc[0].Id;
    	
        taskList.add(nt);
        try{
            if(taskList!= null){
                insert taskList;
            }
            update taskList;

        }
        Catch(Exception e){
			String emsg = e.getMessage();
			System.assert(emsg.contains(System.Label.Standard_Task_Trigger_Error_Label));
        }
        
    }
    
    
}