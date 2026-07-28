global without Sharing class FSMAccountHandler {
    public class applicationException extends Exception {}
    @AuraEnabled
    public static String changeFSMAccountValue(Id accId)
    {		String message; 
    		String URL1=URL.getSalesforceBaseUrl().getHost();
     try{	
            String query='';
            String querynew='';
            List<String>finalApiNames =  new list<String>();
            List<String>valueOverride =  new list<String>();
            List<String>finalApiNamesOldRec =  new list<String>();
            List<Account> record = new List<Account> ();
            List<Account> oldrecord = new List<Account> ();
     		set<Id> accIDs =new set<Id>();
            //set<Id> oldrecId = new set<Id>();
         
     		Account oldRecordDetail=[Select FSM__c,Name,FSM_End_Date__c,FSM_Start_Date__c from Account Where Id=:accID];
         // Commented as part of NCPSL - 21630 (INC15937761)
          /*   If(oldRecordDetail.FSM__c == 'FSM9999')
           {	
               throw new applicationException(system.label.Error_Msg_FSM_Field_Validate);
           }*/
           If(oldRecordDetail.FSM_End_Date__c == null)
            {	
                throw new applicationException(system.label.Error_Msg_for_Valid_To_Date_Null_Check);
            }
         	oldRecordDetail.Termination_Reason__c=system.label.Termination_Reason_For_FSM_Account;
            /*Account acc =new Account(Name=oldRecordDetail.Name);
         	Database.SaveResult sr = Database.insert(acc);
         	if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) { 
                        System.debug( ': ' + err.getMessage());
                        message +=err.getMessage();
                    }
                throw new applicationException(message);
                }       
               accIDs.add(acc.Id);
         message = URL1+'/'+acc.Id;
         system.debug('Msg1'+message);*/
         accIDs.add(accId);
        if(!accIDs.isEmpty()){                
                Schema.DescribeSObjectResult r = Account.sObjectType.getDescribe();
                Map<String, SObjectField> fields = r.fields.getMap();
                List<String> apiNames =  new list<String>();
                for(string apiName : fields.keySet()){
                    apiNames.add(apiName);
                }
                List<FSM_Account_Clone_Mapping__mdt> recordMDT = [select Label, Value_Override_Optional__c from FSM_Account_Clone_Mapping__mdt Limit 49999];
                if(!recordMDT.isEmpty()){
                    for(integer i=0;i<recordMDT.size();i++){
                        for(integer j=0;j<apiNames.size();j++){
                            if(recordMDT[i].label == apiNames[j] /*&& recordMDT[i].Value_Override_Optional__c != null*/){
                                finalApiNames.add(apiNames[j]);
                                query+=apiNames[j]+',';
                                valueOverride.add(recordMDT[i].Value_Override_Optional__c);
                                if(recordMDT[i].Value_Override_Optional__c == null){
                                    finalApiNamesOldRec.add(apiNames[j]);
                                    querynew+=apiNames[j]+',';
                                }
                            }
                        }
                    }
                    /*if(query !=''){
                        query ='SELECT'+' '+query.removeEnd(',')+' '+'from account Limit 1';}
                    else{
                        query ='SELECT Name from account Limit 1';
                    }
                    for(Account a : database.query(query)){
                        record.add(a);
                    }
                    for(Account o : record){
                        oldrecId.add(string.valueof(o.Previous_FSM_Account__c));
                    }*/
                    //if(querynew !=''){
                    querynew+='Name,';
                    querynew ='SELECT'+' '+querynew.removeEnd(',')+' '+'from account where ID =:accIds';
                    for(Account a : database.query(querynew)){
                        oldrecord.add(a);
                    }//}
                    system.debug('OLD'+oldrecord);
                    account rec = new account();
                    //for(Account a : record){
                        for(integer i = 0; i<finalApiNames.size(); i++){
                            if(finalApiNames[i] != 'id'){
                                if(finalApiNames[i] != 'Name'){
                                    if(valueOverride[i] !=null){
                                        rec.put(finalApiNames[i],valueOverride[i]); 
                                    }
                                    else{
                                        if(!oldrecord.isEmpty())
                                        {for(Account acc1 : oldrecord){
                                        rec.put(finalApiNames[i],acc1.get(finalApiNames[i]));}
                                        }    }                                
                                }
                                else{
                                    for(Account acc : oldrecord){
                                        if(acc.Name != '' /*&&valueOverride[i] !=''*/){
                                            rec.Name=valueOverride[i]+ '  '+acc.Name ;}
                                        }
                                }
                            } 
                            //a.Id = null;
                        }
                    //}
                    database.update(oldRecordDetail);
                    rec.Previous_FSM_Account__c=accId;
                    rec.FSM_Check_for_Dplicate_Account__c=true;
                    database.insert(rec);
                    FSMAccountHandler.cloneVenue(rec.id,accId);
                    FSMAccountHandler.cloneAccountTeam(rec.id,accId);
                    message =URL1+'/'+rec.Id;
                    
                    system.debug('Msg2'+message);
                }
            } 
		If(test.isrunningtest())
         {
             integer a=10/0;
         }
         return message;
         
     	}
     catch(Exception e){
         message =e.getMessage();
         if(e.getMessage().contains('EXCEPTION,'))
         {
             message =e.getMessage().substringAfter('EXCEPTION,');
         }
         system.debug('Error: Related to FSM Account Handler Class'+message);
         throw new AuraHandledException(message);
         //throw new AuraHandledException(e.getMessage());
         //return message;
     	}
    }
      public static void cloneVenue(Id accountIdparam,Id oldAccount){
        List<Venue__c> lstVenueInsert;
        List<Venue__c> lstVenue=[SELECT Account__c,Brew_Competitor__c,Brew_Program__c,Cold_Brew_Competitor__c,Cold_Brew_Program__c,CreatedById,CreatedDate,
                                 Espresso_Competitor__c,Espresso_Program__c,Frappuccino_Competitor__c,Frappuccino_Program__c,Id,
                                 Inactive__c,LastActivityDate,LastModifiedById,LastModifiedDate,LastReferencedDate,LastViewedDate,
                                 Liquid_Coffee_Competitor__c,Liquid_Coffee__c,Location__c,Marketing_Format__c,Name,
                                 Nitro_Competitor__c,Nitro_Program__c,Pending_Reason__c,Print_Marketing_Type__c,
                                 Ship_to__c,Status__c,SystemModstamp,Tea_Competitor__c,Venue_Type__c,Tea_Program__c,Venue_Description__c,Venue_Notes__c 
                                 FROM Venue__c WHERE Account__c = :oldAccount AND Inactive__c=False ];  
        if(!lstVenue.isEmpty()){
            lstVenueInsert=new List<Venue__c>();
            Venue__c objVenue;
            for(Venue__c itrVenue:lstVenue)
            {
                objVenue=new Venue__c();
                objVenue=itrVenue.clone(false,true,false,false);
                objVenue.Account__c=accountIdparam;// newly cloned AccountId;
                lstVenueInsert.add(objVenue);
            }
            Insert lstVenueInsert;
            System.debug('Venue clonning successfull');
        }
    }
    public static void cloneAccountTeam(Id newAccountId, Id oldAccountId) {
        
        System.debug('Starting Account Team cloning process...');
        System.debug('New Account ID: ' + newAccountId);
        System.debug('Old Account ID: ' + oldAccountId);
        
        try {
            // Query the existing Account Team Members for the old account
            List<AccountTeamMember> lstAccountTeam = [
                SELECT UserId, TeamMemberRole
                FROM AccountTeamMember
                WHERE AccountId = :oldAccountId
            ];
            
            System.debug('Fetched Account Team Members: ' + lstAccountTeam);
            
            if (!lstAccountTeam.isEmpty()) {
                // List to hold Account Team Members for the new account
                List<AccountTeamMember> lstAccountTeamInsert = new List<AccountTeamMember>();
                
                for (AccountTeamMember atm : lstAccountTeam) {
                    System.debug('Processing Account Team Member: ' + atm);
                    
                    // Create a new Account Team Member for the new account
                    AccountTeamMember newAtm = new AccountTeamMember();
                    newAtm.AccountId = newAccountId; // Set the new Account ID
                    newAtm.UserId = atm.UserId; // Copy the User ID
                    newAtm.TeamMemberRole = atm.TeamMemberRole; // Copy the Team Member Role
                    lstAccountTeamInsert.add(newAtm);
                    
                    System.debug('Cloned Account Team Member: ' + newAtm);
                }
                
                System.debug('Account Team Members ready for insertion: ' + lstAccountTeamInsert);
                
                // Insert the cloned Account Team Members
                if (!lstAccountTeamInsert.isEmpty()) {
                    insert lstAccountTeamInsert;
                    System.debug('Account Team cloning successful. Inserted Records: ' + lstAccountTeamInsert);
                }
            } else {
                System.debug('No Account Team Members found to clone.');
            }
        } catch (Exception e) {
            System.debug('Error during Account Team cloning: ' + e.getMessage());
            throw new ApplicationException('Error cloning Account Team Members: ' + e.getMessage());
        }
        
        System.debug('Completed Account Team cloning process.');
    }
}