/*
 * @author          Vinod Puvvada
 * @date Created    09rd July, 2020
 * @requirement     NCPSL- 2757 , Sprint Release 2.2
 * @description     This Class contains the test Methods for NCP_Related_Account_Services Apex class
 */

@isTest(seeAllData=false)
global class NCP_Related_Account_Services_Test {
    
    static List<Account> accs ;
    static  List<Related_Account__c> daRAs = new List<Related_Account__c>();
    
    @isTest
    static void testCheckForRelated_Account_SAP_Ext_ID() {
        // Getting Integration Profile Id and User Instance
        Profile profileId = [SELECT Id FROM Profile where Name='Integration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id AND Username LIKE 'cpiintegration%' Limit 1];
        System.runAs(thisUser)
        {
            // Fetch Record Type Id For Related Account for NCP Distributor
            Id RelAcc_Dis_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Related_Accounts').getRecordTypeId();
            //create Test Accounts
            accs = NCP_testUtilityClasses.createAccounts();
            
            daRAs.add( new Related_Account__c(Primary_Account__c= accs[0].Id,RecordTypeId = RelAcc_Dis_RTId, 
                                              SAP_Ext_Id__c = '12121+12341+RE', Broadliner_Customer_Number__c ='151515',
                                              Distributor_Active__c = 'yes',Related_Account__c=accs[0].Id )) ;
            
            daRAs.add( new Related_Account__c(Primary_Account__c= accs[0].Id,RecordTypeId = RelAcc_Dis_RTId, 
                                              SAP_Ext_Id__c = '12121+12341965+RE', Broadliner_Customer_Number__c ='1515515',
                                              Distributor_Active__c = 'yes',Related_Account__c=accs[0].Id )) ;
            
            Id pId;
            List<Account> daAccs = new List<Account>();
            for(Account daAcc : accs)
            {
                if( daAcc.SAP_Ext_ID__c =='12341')
                {
                    pId = daAcc.Id;
                }
            }
            List<Account> daAccs1= new List<Account>();
            for(Account daAcc : accs){
                if(pId <> daAcc.Id){
                    daAcc.name= 'Placeholder Account DBA- Do Not Edit' ;
                    daAcc.SAP_Ext_ID__c = System.Label.Related_Account_Placeholder;
                    daAccs1.add(daAcc);
                    
                }
            }
            Database.update (daAccs1,false);
            upsert daRAs;
            System.debug('daRAs'+daRAs );
        }
    }
}