/*
@Author:-Vinod Puvvada
@Date Created :- 19th, January, 2020
@Description :- This is a test Class written for NCP_GPOServices.apc class
Components that this test class checks for 

*/


@isTest(seeAllData=false)
private class NCP_GPOServices_Test {
    /*Check for Non Overlapping Periods with Trigger Records */
    @isTest
    static void checkGPOsWithOutOverlapping(){
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Group_Purchasing_Organization__c> glist=new List<Group_Purchasing_Organization__c>();
        
        Group_Purchasing_Organization__c g=new Group_Purchasing_Organization__c();
        g.Valid_From__c=System.today();
        g.Valid_To__c=System.today()+10;
        g.Account__c=acs[0].Id;
        g.GPO__c='GPO0001';
        
        glist.add(g);
        
        Group_Purchasing_Organization__c g1=new Group_Purchasing_Organization__c();
        g1.Valid_From__c=System.today()+11;
        g1.Valid_To__c=System.today()+15;
        g1.Account__c=acs[0].Id;
        g1.GPO__c='GPO0002';
        glist.add(g1);
        
        insert glist;
        System.assert(g1.Id <> null);
        System.assert(g.Id <> null);
	
        
     }
    /*Check for Overlapping Periods with Trigger Records */
    @isTest
    static void checkGPOsWithOverlapping(){
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Group_Purchasing_Organization__c> glist=new List<Group_Purchasing_Organization__c>();
        
        Group_Purchasing_Organization__c g=new Group_Purchasing_Organization__c();
        g.Valid_From__c=System.today();
        g.Valid_To__c=System.today()+10;
        g.Account__c=acs[0].Id;
        g.GPO__c='GPO0001';
        
        glist.add(g);
        
        Group_Purchasing_Organization__c g1=new Group_Purchasing_Organization__c();
        g1.Valid_From__c=System.today()+5;
        g1.Valid_To__c=System.today()+11;
        g1.Account__c=acs[0].Id;
        g1.GPO__c='GPO0002';
        glist.add(g1);
        
        try{
			insert glist;
        }catch(Exception e){
            System.debug('Message 2 '+e.getMessage());
            String emsg = e.getMessage();
			System.assert(emsg.contains('Please update the Valid From/Valid To dates to ensure no overlap among other existing GPO Records with respect to Account'));
        }
        
     }
    /*Check for Non-Overlapping Periods with DB Records */
    @isTest
    static void checkGPOsWithOutOverlappingDBRecs(){
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Group_Purchasing_Organization__c> glist=new List<Group_Purchasing_Organization__c>();
        
        Group_Purchasing_Organization__c g=new Group_Purchasing_Organization__c();
        g.Valid_From__c=System.today();
        g.Valid_To__c=System.today()+10;
        g.Account__c=acs[0].Id;
        g.GPO__c='GPO0001';
        insert g;
        
        
        Group_Purchasing_Organization__c g1=new Group_Purchasing_Organization__c();
        g1.Valid_From__c=System.today()+11;
        g1.Valid_To__c=System.today()+15;
        g1.Account__c=acs[0].Id;
        g1.GPO__c='GPO0002';
        
        insert g1;
        System.assert(g1.Id <> null);
        System.assert(g.Id <> null);
	
        
     }
    /*Check for Overlapping Periods with DB Records */
     @isTest
    static void checkGPOsWithOverlappingDBRecs(){
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Group_Purchasing_Organization__c> glist=new List<Group_Purchasing_Organization__c>();
        
        Group_Purchasing_Organization__c g=new Group_Purchasing_Organization__c();
        g.Valid_From__c=System.today();
        g.Valid_To__c=System.today()+10;
        g.Account__c=acs[0].Id;
        g.GPO__c='GPO0001';
        insert g;
        
        
        Group_Purchasing_Organization__c g1=new Group_Purchasing_Organization__c();
        g1.Valid_From__c=System.today()+1;
        g1.Valid_To__c=System.today()+9;
        g1.Account__c=acs[0].Id;
        g1.GPO__c='GPO0002';
        
        try{
			insert g1;
        }catch(Exception e){
            String emsg = e.getMessage();
			System.assert(emsg.contains('Please update the Valid From/Valid To dates to ensure no overlap among other existing GPO Records with respect to Account'));
        }
	
        
     }
    /*Check for Valid TO Date is after Valid From Date */
    @isTest
    static void checkGPOsDates(){
        List<Account> acs =  NCP_testUtilityClasses.createAccounts();
        List<Group_Purchasing_Organization__c> glist=new List<Group_Purchasing_Organization__c>();
        
        Group_Purchasing_Organization__c g=new Group_Purchasing_Organization__c();
        g.Valid_From__c=System.today()+10;
        g.Valid_To__c=System.today();
        g.Account__c=acs[0].Id;
        g.GPO__c='GPO0001';
        
        try{
			insert g;
        }catch(Exception e){
            String emsg = e.getMessage();
			System.assert(emsg.contains('Valid To Date must be after the Valid From Date'));
        }
	
        
     }
}
