/**
* Class Name: AccountTeamValidation
* Created By:Hitesh Mittal
* Created On: 28-Feb-2020
* Requirement/Project Name:MVP+ Sprint 1: NCPSL-3403,3404
* Description:This class validates the data enter in Account Team Records.
*/
public with sharing class AccountTeamValidation {
    //NCPSL-18759 Fetching profile Name
    public static Final String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
    public static Final Integer UserCount =[SELECT Count() FROM PermissionSetAssignment WHERE Assignee.Name =: userInfo.getName() AND PermissionSet.Name ='Corporate_Account_Management' LIMIT 1];
    
    private AccountTeamValidation(){
        //Empty Constructor
    }
    /* Method Name -validateInsert
* Description -Whenever Account team record will be insert this section will be called and validate that with same role
two records should not be created and for Foodservice picklist value in account No ROS record will be created and
for Workplace market place picklist value no BDM record will be created */
    public static void validateInsert(List<AccountTeamMember> newaccList) 
    {	try{
        set<Id> accIDs =new set<Id>();
        //NCPSL-18759: commented and added as global variable
        //Id profileId=userinfo.getProfileId();
        //String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        Boolean emptyListCheck = profileName !=system.label.SYS_SystemAdmin;
        for(AccountTeamMember a: newaccList){
            accIDs.add(a.AccountId);
        }
        
        //Uncomment Below code if we want use standard button to add Account Team Records 
        /*
List<String> accTeamCheckDup =new List<String>();
for(integer i =0; i<accTeamRole.size(); i++)
{for(integer j =i+1; j<accTeamRole.size(); j++)
{
if(accTeamRole[i] == accTeamRole[j])
{
accTeamCheckDup.add(accTeamRole[i]);
}
}} */
        if(emptyListCheck){//Added as part of NCPSL-18759 to avoid unneccesary query  
        List<Account> accList =[Select Id, RecordType.Name,Price_Group__c from account where Id IN : accIDs AND Account_Type__c NOT IN ('Corporate Account', 'Regional Account')];
        List<AccountTeamMember> accTeamList=[select TeamMemberRole,UserId,AccountId from AccountTeamMember where AccountId IN : accIDs and Account.RecordType.DeveloperName NOT IN ('Corporate_Account')];
        //if(emptyListCheck){//Commented as part of NCPSL-18759
        //Commented as a part of NCPSL-19230
         //channelAndTeamRoleInsertCheck(newaccList,accList,profileName);
        //}
        map<string, string> accTeamMemberRoleMap = new map<string, string>();
        Schema.DescribeFieldResult fieldResult = AccountTeamMember.TeamMemberRole.getDescribe();
		List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
 
		for( Schema.PicklistEntry v : values) {
            accTeamMemberRoleMap.put(v.getValue(),v.getLabel());
		}
        if(emptyListCheck && !accTeamList.isEmpty() ){   
                for(AccountTeamMember accNew:newaccList){
                    for(AccountTeamMember ac:accTeamList){
                        If(ac.AccountId == accNew.AccountId && ac.TeamMemberRole == accNew.TeamMemberRole){
                            String errorMsg='A '+ accTeamMemberRoleMap.get(accNew.TeamMemberRole) + ' user has already been added to this Account Team.';
                            accNew.addError(errorMsg);
                        }
                        //If account team record exists but role doesn't exist.
                        //Uncomment Below code if we want use standard button to add Account Team Records 
                        /*else If(ac.AccountId == accNew.AccountId && accTeamCheckDup.contains(accNew.TeamMemberRole)){
String errorMsg='You may not add multiple members to the Account Team with the ' +accNew.TeamMemberRole+' role.';
accNew.addError(errorMsg);
}*/
                    }}
            //}
            //If No account team record exists
            //Uncomment Below code if we want use standard button to add Account Team Records 
            /*else if(accTeamList.isEmpty() &&  !newaccList.isEmpty()){
for(AccountTeamMember accNew:newaccList){
If( accTeamCheckDup.contains(accNew.TeamMemberRole)){
String errorMsg='You may not add multiple members to the Account Team with the ' +accNew.TeamMemberRole+' role.';
accNew.addError(errorMsg);
}
}
} */
            }
        }
    }
     catch(Exception e){
         System.debug('##Exception in AccountTeamValidation class in validateInsert Method'+e);
     }
    }
    /* Method Name -validateUpdate
* Description -Whenever Account team record will be updated this section will be called and validate that with same account team role
2 records should not be Updated and for Foodservice picklist value in account No ROS will be updated and for Workplace
market place picklist value no BDM will be updated */
    public static void validateUpdate(List<AccountTeamMember> accList,List<AccountTeamMember> oldaccList) 
    {	try{
        set<Id> accIDs =new set<Id>();
        set<Id> accOldIDs =new set<Id>();
        //Commented as part of NCPSL-18759 
        //Id profileId=userinfo.getProfileId();
        //String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        Boolean emptyListCheck = False;
        for(AccountTeamMember a: accList){
            accIDs.add(a.AccountId);
        }
        for(AccountTeamMember a: oldaccList){
            accOldIDs.add(a.AccountId);
        }
        emptyListCheck = profileName !=system.label.SYS_SystemAdmin;
        //Added if condition as part of NCPSL-18759 to avoid unneccesary query  
        if(emptyListCheck){ 
        List<Account> accList1 =[Select Id, RecordType.Name,Price_Group__c from account where Id IN : accIDs AND Account_Type__c NOT IN ('Regional Account','Corporate Account')];
        List<AccountTeamMember> accOldTeamList=[select TeamMemberRole,UserId,AccountId from AccountTeamMember where AccountId IN : accOldIDs AND Account.RecordType.DeveloperName != 'Corporate_Account'];
        if(!accOldTeamList.isEmpty() && !accList.isEmpty()){
            emptyListCheck = profileName !=system.label.SYS_SystemAdmin;
        }
        //Commented as part of NCPSL-18759
        //if(emptyListCheck){ 
            UpdateAccountTeamRecCheck(accList , accOldTeamList);
            //}
        //Commented as a part of NCPSL-19230
        /*if(profileName !=system.label.SYS_SystemAdmin)
        {channelAndTeamRoleUpdateCheck(accList,accList1);}*/
        }
    }catch(Exception e){
        System.debug('##Exception in AccountTeamValidation class in validateUpdate Method'+e);
    }
    }
    /* Method Name -validateNationalAccountTeamRecordInsert
     * Description -Whenever National Account team record will be updated this section will be called and validate that
                    User should not add TeamMember Role Other than NAE and for same user will be notified*/
    public static void validateNationalAccountTeamRecordInsert(List<AccountTeamMember> newaccList , Set<Id> accID , String ProfileName){
        List<Account> nationalAccList =[Select Id, RecordType.Name from account where Id IN : accID AND RecordType.DeveloperName = 'Corporate_Account'];
        try {
            //Commented as part of NCPSL-18759
            //String UserName= userInfo.getName();
            Boolean emptyListCheck = False;
            //Commented as part of NCPSL-18759
            //Integer UserCount =[SELECT Count() FROM PermissionSetAssignment WHERE Assignee.Name =: UserName AND PermissionSet.Name ='Corporate_Account_Management' LIMIT 1];
            if(!newaccList.isEmpty() && !nationalAccList.isEmpty()){
                emptyListCheck = UserCount>0 && !ProfileName.equals('System Administrator');
            }
            if(emptyListCheck){
                for(Account acc:nationalAccList){
                        for(AccountTeamMember ac:newaccList){
                            //Added 'Sales Analyst'as part of NCPSL-22795
                            If(acc.Id == ac.AccountId && (ac.TeamMemberRole !='NAE' && ac.TeamMemberRole != 'Sales Analyst'))
                            {
                                ac.addError(system.label.Restrict_selection_of_NAE_role_in_National_Account_Team_Record);
                            }}
                    }
            }}
        catch(Exception e){
            system.debug('##Exception in AccountTeamValidation class in validateNationalAccountInsert Method'+e);
        }
    }
    /* Method Name -validateNationalAccountTeamRecordUpdate
     * Description -Whenever National Account team record will be updated this section will be called and validate that
                    User should not add TeamMember Role Other than NAE and for same user will be notified*/
    public static void validateNationalAccountTeamRecordUpdate(List<AccountTeamMember> newaccList , Set<Id> accIDs , String ProfileName){
        List<AccountTeamMember> accTeamList =[SELECT Id, AccountId, UserId, TeamMemberRole FROM AccountTeamMember where Id IN : accIDs AND Account.RecordType.DeveloperName = 'Corporate_Account'];
        try {
            //Commented as part of NCPSL-18759
            //Integer UserCount =[SELECT Count() FROM PermissionSetAssignment WHERE Assignee.Name =: userInfo.getName() AND PermissionSet.Name ='Corporate_Account_Management' LIMIT 1];
            Boolean emptyListCheck = False;
            if(!newaccList.isEmpty() && !accTeamList.isEmpty()) {
                emptyListCheck = UserCount>0 && !ProfileName.equals('System Administrator');
            }
            if(emptyListCheck){
                    for(AccountTeamMember a:newaccList)
                    {	  for(AccountTeamMember ac:accTeamList){
                        //Added 'Sales Analyst'as part of NCPSL-22795
                        if((a.Id == ac.Id) && (a.TeamMemberRole != 'NAE' && a.TeamMemberRole != 'Sales Analyst' )){
                            a.addError(system.Label.Restrict_selection_of_NAE_role_in_National_Account_Team_Record);
                        }}
                    }
            }
        }
        catch(Exception e){
            system.debug('##Exception in AccountTeamValidation class in validateNationalAccountTeamRecordUpdate Method'+e);
        }
    }
    
    
        /* Method Name -channelAndTeamRoleInsertCheck
     * Description -Whenever account team record is inserted it will check the relation between channel and Team Role*/
    //NCPSL-19230 Commenting the below method to get rid of Validation rule
    /*public static void channelAndTeamRoleInsertCheck(List<AccountTeamMember> newaccList , List<Account> accList, String profileName){    
        for(Account acc:accList){
                    for(AccountTeamMember ac:newaccList){
                        //NCPSL-13669 Commenting the below 2 Lines of code to get rid of the issue after deployment on 29 Jan,2021
                        /*If(acc.Id == ac.AccountId && acc.Price_Group__c =='UJ' && ac.TeamMemberRole =='ROS')
                        {ac.addError(system.label.Restrict_selection_of_Role_in_account_team_record_for_Food_Service_Channel);}*/
                       /*If(acc.Id == ac.AccountId && acc.Price_Group__c =='UK' && (ac.TeamMemberRole =='BDM' || ac.TeamMemberRole =='Sr. BDM'))
                        {ac.addError(system.label.Restrict_selection_of_Role_in_account_team_record_for_Work_Place_Channel);}
                    }}
    }*/
    
       /* Method Name -channelAndTeamRoleUpdateCheck
     * Description -Whenever account team record is updated it will check the relation between channel and Team Role*/
     //NCPSL-19230 Commenting the below method to get rid of Validation rule
   /*public static void channelAndTeamRoleUpdateCheck(List<AccountTeamMember> accList , List<Account> accList1){
                for(Account acc:accList1){
                    for(AccountTeamMember ac:accList){
                        //NCPSL-13669 Commenting the below 2 Lines of code to get rid of the issue after deployment on 29 Jan,2021                        
                        /*If(acc.Id == ac.AccountId && acc.Price_Group__c =='UJ' && ac.TeamMemberRole =='ROS')
                        {ac.addError(system.label.Restrict_selection_of_Role_in_account_team_record_for_Food_Service_Channel);}*/
                       /*If(acc.Id == ac.AccountId && acc.Price_Group__c =='UK' && (ac.TeamMemberRole =='BDM' || ac.TeamMemberRole =='Sr. BDM'))
                        {ac.addError(system.label.Restrict_selection_of_Role_in_account_team_record_for_Work_Place_Channel);}
                    }}
    }*/
    
     /* Method Name -UpdateAccountTeamRecCheck
     * Description -Whenever account team record is updated it will check the existing Team Role record should not present*/
    public static void UpdateAccountTeamRecCheck(List<AccountTeamMember>accList , List<AccountTeamMember> accOldTeamList){
                
        map<string, string> accTeamMemberRoleMap = new map<string, string>();
        Schema.DescribeFieldResult fieldResult = AccountTeamMember.TeamMemberRole.getDescribe();
		List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
 
		for( Schema.PicklistEntry v : values) {
            accTeamMemberRoleMap.put(v.getValue(),v.getLabel());
		}	
        for(AccountTeamMember accNew:accList){
                    for(AccountTeamMember accOld:accOldTeamList){
                        If(accOld.AccountId == accNew.AccountId && (accOld.TeamMemberRole == accNew.TeamMemberRole && accOld.UserId != accNew.UserId)){
                            String errorMsg='A '+ accTeamMemberRoleMap.get(accNew.TeamMemberRole) + ' user has already been added to this Account Team.';
                            accNew.addError(errorMsg);
                        }
                    }}
    }
}