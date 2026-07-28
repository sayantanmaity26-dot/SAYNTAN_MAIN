/**
* Class Name: AccountTriggerHandler
* Created By:Rohith Ballal
* Created On: 4-Oct-2019
* Requirement/Project Name:Sprint 2: NCPSL-218
* Description:This Handler class invokes Service class to create price book on SAP Accounts
*/
public without sharing class AccountTriggerHandler {

    public static void triggerHandler() {
        String profile_Name = [select Id,Name from Profile where id=:UserInfo.getProfileId()].Name;
        
        // Get the Authorized User For this trigger to Run From Custom Label
        Boolean userCheck = (System.label.Related_Account_Trigger_User_Name).contains(UserInfo.getName());
        Boolean userCheck_For_Delete = (System.label.Account_Delete_For_Placeholder_Logic).contains(profile_Name);

        List<Account> lstAccs = new List<Account>();
        if ( Trigger.isAfter ) 
        {
            if ( Trigger.isInsert ) 
            {
                AccountServices.createPriceBook('Insert');

                //Added by Vinod Puvvada NCPSL-2757 Release 2.2
                if(userCheck)
                {
                    AccountServices.replaceRAPlaceHolders( (List<Account>) Trigger.new );
                }

            } else if ( Trigger.isUpdate ) 
            {
                //Added as part of NCPSL-24002
                AccountServices.SyncSAPandNPSStatus(Trigger.new, Trigger.oldMap);

                AccountServices.createPriceBook('Update');
                //added as part of NCPSL-23271
                AccountServices.processOnboardingCleanup((List<Account>) Trigger.new,(Map<Id, Account>) Trigger.oldMap);
                AccountServices.generateMG5CustomerGroupData((Map<Id, Account>) Trigger.oldMap, (Map<Id, Account>) Trigger.newMap);
                
                //Added as part of NCPSL-23571
                AccountServices.SentEmailToDigitalTeam( (List<Account>) Trigger.new,(Map<Id, Account>) Trigger.oldMap );
                
                //Added by Vinod Puvvada NCPSL-2757, Release 2.2
                if(userCheck)
                {
                    AccountServices.replaceRAUpdateDelete( (Map<Id,Account>) Trigger.oldMap, (List<Account>) Trigger.new, Trigger.operationType);
                    AccountServices.replaceRAPlaceHolders( (List<Account>) Trigger.new );
                }
            } else if ( Trigger.isDelete && userCheck_For_Delete) 
            {
                AccountServices.replaceRAUpdateDelete( (Map<Id,Account>) Trigger.oldMap, (List<Account>) Trigger.new, Trigger.operationType);  
            }
        } else {                        
            // Trigger.isBefore
            if ( Trigger.isInsert ) { 
                AccountServices.updateRecordType(Trigger.new);
                AccountServices.SaleOrgAndDistChannelUpdation(Trigger.new);
            } else if ( Trigger.isUpdate ) {
                AccountServices.DataTeamupdateRecordType(Trigger.new,(Map<Id, Account>) Trigger.oldMap);
                AccountServices.generateMG5BrandData((Map<Id, Account>) Trigger.oldMap, (Map<Id, Account>) Trigger.newMap);
                  AccountServices.SaleOrgAndDistChannelUpdation(Trigger.new);
            }
        }
    }
   
}