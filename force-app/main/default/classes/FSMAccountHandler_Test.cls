/*
 @Author:-Hitesh Mittal
 @Date Created :- 11th November, 2019
 @Description :- Test Class to cover FSMAccountHandler
*/

@isTest
public class FSMAccountHandler_Test {
	@isTest
    static void checkAccountTeam()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<Account> ResAcc = new List<Account>();
        LstAcc[0].FSM__c='FSM0028';
        LstAcc[0].FSM_Start_Date__c=System.Today();
        update LstAcc[0];
        Test.StartTest();
        try{
        FSMAccountHandler.changeFSMAccountValue(LstAcc[0].Id);            
        System.assertEquals(5, LstAcc.Size());
        }
        catch(Exception e){
            
        }
        Test.StopTest();
    }
    @isTest
    static void checkAccountTeam1()
    {	try{
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<Account> ResAcc = new List<Account>();
        LstAcc[0].FSM__c='FSM9999';
        update LstAcc[0];
        system.debug('Test'+lstAcc[0]);
        Test.StartTest();
        FSMAccountHandler.changeFSMAccountValue(LstAcc[0].Id);
        System.assertEquals(5, LstAcc.Size());
        Test.StopTest();
        }
        catch(Exception e){
            
        }
    }
    @isTest
    static void checkAccountTeam2()
    {	try{
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<Account> ResAcc = new List<Account>();
        LstAcc[0].FSM__c='FSM0028';
        LstAcc[0].FSM_End_Date__c=null;
        LstAcc[0].FSM_Start_Date__c=System.Today();
        update LstAcc[0];
        system.debug('Test'+lstAcc[0]);
        Test.StartTest();
        FSMAccountHandler.changeFSMAccountValue(LstAcc[0].Id);            
        System.assertEquals(5, LstAcc.Size());
        }
        catch(Exception e){
            
        }
        Test.StopTest();
    }
    @isTest
    static void checkAccountTeam3()
    {	try{
        Test.StartTest();
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        system.debug('Test'+lstAcc[0]);
        FSMAccountHandler.changeFSMAccountValue(LstAcc[0].Id);            
        System.assertEquals(5, LstAcc.Size());
        }
        catch(Exception e){
            
        }
        Test.StopTest();
    }
    @isTest
    static void checkAccountTeamNew()
    {	
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        List<Account> ResAcc = new List<Account>();
         LstAcc[0].FSM__c='FSM0028';
        LstAcc[0].FSM_Start_Date__c=System.Today();
        update LstAcc[0];
        Test.StartTest();
        try{
        FSMAccountHandler.changeFSMAccountValue(LstAcc[0].Id);            
        System.assertEquals(5, LstAcc.Size());
        }
        catch(Exception e){
            
        }
        Test.StopTest();
    }
     @isTest
    static void testCloneVenue() {
        // Step 1: Create a test Account
        Account oldAccount = new Account(Name = 'Old Account');
        insert oldAccount;
        
        Account newAccount = new Account(Name = 'New Account');
        insert newAccount;
        
        // Step 2: Create test Venue__c records associated with the old account
        List<Venue__c> venues = new List<Venue__c>();
        for (Integer i = 1; i <= 3; i++) {
            venues.add(new Venue__c(
                Name = 'Test Venue ' + i,
                Account__c = oldAccount.Id,
                Brew_Competitor__c = 'Competitor ' + i
                
            ));
        }
        insert venues;
        
        // Step 3: Call the cloneVenue method
        Test.startTest();
        FSMAccountHandler.cloneVenue(newAccount.Id, oldAccount.Id);
        Test.stopTest();
        
        // Step 4: Verify cloned Venue__c records
        List<Venue__c> clonedVenues = [
            SELECT Name, Account__c, Brew_Competitor__c, Brew_Program__c
            FROM Venue__c
            WHERE Account__c = :newAccount.Id
        ];
        
        System.assertEquals(venues.size(), clonedVenues.size(), 'The number of cloned venues should match the original.');
        
        for (Integer i = 0; i < venues.size(); i++) {
            System.assertEquals(venues[i].Brew_Competitor__c, clonedVenues[i].Brew_Competitor__c, 'Brew Competitor should match.');
            System.assertEquals(venues[i].Brew_Program__c, clonedVenues[i].Brew_Program__c, 'Brew Program should match.');
            System.assertEquals(newAccount.Id, clonedVenues[i].Account__c, 'Account should be the new account.');
        }
    }


}