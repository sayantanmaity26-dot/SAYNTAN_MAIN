/*
 @Author:-Vinod Puvvada
 @Date Created :- 11th November, 2019
 @Description :- This is a test Class written for LWCDataTableController.apxc class
    */
@isTest(seeAllData=false)
public class NCP_LWCDataTableController_Test {
@isTest
    static void checkTheDeletionoFSobject(){
        
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        LWCDataTableController.deleteSObject(acs[0]);
        
    }
    
    @isTest
    static void checkTheInitRecords(){
        
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        String str=(String)acs[0].Id;
        LWCDataTableController.initRecords('Account','Name',str,'Name','ASC',true,true,'Test Account');
        LWCDataTableController.initRecords('Account','Name',str,'Name','ASC',true,true,'1234');
        
    }
    
        @isTest
    	static void checkTheInitRecordsWithBlankRecId(){
        
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        
        LWCDataTableController.initRecords('Account','Name','','Name','ASC',true,true,'Test Account');
        
    }
     @isTest
    	static void checkInitRecordsBlankRecIdFilter(){
        
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
            Opportunity o=new Opportunity();
            o.AccountId=acs[0].Id;
            o.Amount=1000;
            o.Name='Test Opp';
            o.StageName='Target';
            o.CloseDate=System.today();
            insert o;
            
            List<String> lst=new List<String>();
            lst.add('Tes');
            lst.add('Test');
            String reqFilter=JSON.serialize(lst);
       // LWCDataTableController.initRecords('Opportunity','Name','','Name','ASC',true,true,reqFilter);
        
        
    }
   @isTest
    	static void checkInitRecordsForOpportunityFilter(){
        
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
            Opportunity o=new Opportunity();
            o.AccountId=acs[0].Id;
            o.Amount=1000;
            o.Name='Test Opp';
            o.StageName='Target';
            o.CloseDate=System.today();
            insert o;
            
            List<String> lst=new List<String>();
            lst.add('Tes');
            lst.add('Test');
            String reqFilter=JSON.serialize(lst);
       		LWCDataTableController.initRecords('Opportunity','Name','','Name','ASC',true,true,reqFilter);
        
        
    }
    
}