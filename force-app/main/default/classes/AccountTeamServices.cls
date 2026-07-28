/**
* Class Name: AccountTeamServices
* Created By:Hitesh Mittal
* Created On: 12-Feb-2020
* Requirement/Project Name : NCPSL-2561
* Description:This Handler class checks for edit, update , delete action performed on account team members records.
* Class modified for Requirement: NCPSL-13723
*/
public with sharing class AccountTeamServices {
    //NCPSL-18759 Fetching profile Name
    public static Final String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
    
    public static void triggerHandlerInsert(List<AccountTeamMember> newaccList) 
    {	
        set<Id> accIDs =new set<Id>();
        //Id profileId=userinfo.getProfileId();
        //String profileName=[Select Id,Name from Profile where Id=:profileId].Name; by yogita
        for(AccountTeamMember a: newaccList){
            		a.AccountAccessLevel='Edit';
                    a.ContactAccessLevel='Edit';
                    a.CaseAccessLevel='Edit';
                    a.OpportunityAccessLevel='Edit';
                    accIDs.add(a.AccountId);
                }
        List<Account> accList =[Select Id, RecordType.Name from account where Id IN : accIDs AND RecordType.Name = 'Customer (SAP)'];
        
        try {
            AccountTeamValidation.validateNationalAccountTeamRecordInsert(newaccList,accIDs,profileName);
            AccountTeamValidation.validateInsert(newaccList);
          }
        catch(Exception e){
            system.debug('##Exception in AccountTeamTriggerHandler class in triggerHandlerInsert Method'+e);
        }}
    public static void triggerHandlerUpdate(List<AccountTeamMember> accList,List<AccountTeamMember> oldaccList) 
    {
        try {
            set<Id> accIDs =new set<Id>();
            //Id profileId=userinfo.getProfileId();
            //String profileName=[Select Id,Name from Profile where Id=:profileId].Name; by yogita
            Boolean emptyListCheck = False;
            List<AccountTeamMember> accTeamVar= new List<AccountTeamMember>();
            for(AccountTeamMember accTeam:accList){
               	    accTeam.AccountAccessLevel='Edit';
                    accTeam.ContactAccessLevel='Edit';
                    accTeam.CaseAccessLevel='Edit';
                    accTeam.OpportunityAccessLevel='Edit';
                accTeamVar.add(accTeam);
            }
            for(AccountTeamMember a: oldaccList){       
                accIDs.add(a.Id);
            }
            List<AccountTeamMember> accTeamList =[SELECT Id, AccountId, UserId, TeamMemberRole FROM AccountTeamMember where Id IN : accIDs AND Account.RecordType.Name = 'Customer (SAP)'];
            Map<Id, AccountTeamMember> AccountTeamRecDetail = new Map<Id, AccountTeamMember>(
                [SELECT Id, AccountId, UserId, TeamMemberRole FROM AccountTeamMember 
                 where Id IN : accIDs AND Account.RecordType.Name = 'Customer (SAP)']
            );
            /* Added Manager and Sr. Manager role check for NCPSL-13723 variables are roleInfo and roleCheck*/
            /* Added % before Director as part of story NCPSL-22025 */
            Map<Id , UserRole> roleInfo = new Map<Id, UserRole>(
                [SELECT Id, UserRole.Name 
                 FROM UserRole
                 WHERE UserRole.Name LIKE '%Director%' OR UserRole.Name LIKE 'Sr. Manager%'
                ]
            );
            Boolean roleCheck = roleInfo.containsKey(Userinfo.getUserRoleId());

            AccountTeamValidation.validateNationalAccountTeamRecordUpdate(accList,accIDs,profileName);
            AccountTeamValidation.validateUpdate(accList,oldaccList);

            /*Role Check is applied for Accounts that have record type = Customer SAP */
            if(!accTeamVar.isEmpty() && !AccountTeamRecDetail.isEmpty()) {
                emptyListCheck=True;
            }

            if(roleCheck && emptyListCheck){
                system.debug('User is a Manager or Sr. Manager');
            }else if(!((system.label.Profile_Check_for_Account_Team_Member).Contains(profileName)) && emptyListCheck){
                   for(AccountTeamMember a:accTeamVar)
                        {	  //for(AccountTeamMember ac:accTeamList){
                                    if((a.Id == AccountTeamRecDetail.get(a.Id).ID) && (a.TeamMemberRole != AccountTeamRecDetail.get(a.Id).TeamMemberRole || a.UserId != AccountTeamRecDetail.get(a.Id).UserId)){
                                        a.addError(system.label.Restrict_access_Account_Team_validation_error);
                                    }//}
                        }}  
        }
        catch(Exception e){
            system.debug('##Exception in AccountTeamTriggerHandler class in triggerHandlerUpdate Method'+e);
        }
    }
    
    public static void triggerHandlerDelete(List<AccountTeamMember> oldaccList) 
    {	
        set<Id> accIDs =new set<Id>();
        //Id profileId=userinfo.getProfileId();
        //String profileName=[Select Id,Name from Profile where Id=:profileId].Name; by yogita
        /* Added Manager and Sr. Manager role check for NCPSL-13723 variables are roleInfo and roleCheck*/
        /* Added % before Director as part of story NCPSL-22025 */
        Map<Id , UserRole> roleInfo = new Map<Id, UserRole>(
            [SELECT Id, UserRole.Name 
             FROM UserRole
             WHERE UserRole.Name LIKE '%Director%' OR UserRole.Name LIKE 'Sr. Manager%'
            ]
        );
        Boolean roleCheck = roleInfo.containsKey(Userinfo.getUserRoleId());
        try {
            for(AccountTeamMember a: oldaccList){       
                    accIDs.add(a.Id);
                }
            List<AccountTeamMember> accTeamRecList =[SELECT Id, AccountId, UserId, TeamMemberRole FROM AccountTeamMember where Id IN : accIDs AND Account.RecordType.Name = 'Customer (SAP)'];
            /*Role Check is applied for Accounts that have record type = Customer SAP */
            if(roleCheck && !accTeamRecList.isEmpty()){
                system.debug('User is a Manager or Sr. Manager');
            }else if(!((system.label.Profile_Check_for_Account_Team_Member).Contains(profileName)) && !accTeamRecList.isEmpty()){
                 	  for(sObject ac:Trigger.old){
                                ac.addError(system.label.Restrict_access_Account_Team_validation_error);}
					}}
        catch(Exception e){
            system.debug('##Exception in AccountTeamTriggerHandler class in triggerHandlerDelete Method'+e);
        }}
}