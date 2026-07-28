/**
* Class Name: AccountServices
* Created By:Rohith Ballal
* Created On: 9-Oct-2019
* Requirement/Project Name:Sprint 2: NCPSL-218
* Description:This Service class creates price book on SAP Accounts
*/
public with sharing class AccountServices {
    public static boolean isExecuting = false;
    public static boolean isMG5Executing = true;
    public static String NPS_SALESFORCE_ADMIN = 'US: NPS Salesforce Admin';
/*CheckAccountTeam is invoked from the 'SendAccountToSAP' flow. 
 Added as part of NCPSL-227*/
    
    @InvocableMethod
    public static List<Account> checkAccountTeam(List<Account> lstAcc)
    {        
        List<Account> lstAccount = new List<Account>();       
        Set<Id> accountIds = new Set<Id>();
        Map<Id, String> accChannel= new Map<Id, String>();

        for(Account SapAcc:lstAcc)   
        {         
            accountIds.add(SapAcc.Id);
            accChannel.put(SapAcc.Id,SapAcc.Price_Group__c);
        }
                
         for (AccountTeamMember accTeamMember : [SELECT TeamMemberRole, Id, AccountId From AccountTeamMember where AccountID in :accountIds And ((TeamMemberRole IN ('BDM','NAE','Sr. BDM') and account.Price_Group__c='UJ') OR (TeamMemberRole IN ('NAE','ROS') and account.Price_Group__c='UK')) LIMIT 1])
            {   
                Account acc= new Account();
                acc.Id=accTeamMember.AccountId;
                acc.AllowSapSubmission__c = False;
                if(accChannel.get(accTeamMember.AccountId) =='UK')
                {acc.AllowSapSubmission__c = True;}
                acc.Price_Group__c =accChannel.get(accTeamMember.AccountId);
                
                for (AccountTeamMember accTeamMemberBDM : [SELECT TeamMemberRole, Id, AccountId From AccountTeamMember where AccountID in :accountIds and TeamMemberRole = 'ROS' and account.Price_Group__c='UJ' LIMIT 1])
             {  
                acc.AllowSapSubmission__c = True;
                acc.Price_Group__c =accChannel.get(accTeamMember.AccountId);
            }
                lstAccount.add(acc);
        }       
  
        if(lstAccount.size()>0)
        {   
            List<Database.UpsertResult> urlList = database.upsert(lstAccount,false);
            return lstAccount;
        }
        else
        {                 
            return lstAcc;
        }
    
    }


    /**
     *  Helper method used in Account trigger to handle price book creation/update
     *  when Account is being updated from SAP.
     *  @name           createPricebook
     *  @author         Griffin Melnick, griffin DOT melnick AT accenture DOT com
     *  @param          strContext  context of trigger
     *  @since          1.0
     *  @version        2.1.01
     */
    public static void createPriceBook(String strContext) {
        if ( AccountServices.isExecuting ) { return; }
        isExecuting = true;             // prevents trigger recursion

        /* get all related account SAP IDs */
        Set<String> acctSapIdSet = new Set<String>();
        for ( Account acct : (List<Account>)Trigger.new ) {
            acctSapIdSet.add(acct.SAP_Ext_ID__c);
        }

        /* query for existing price books based on SAP ID */
        Map<String, Id> disChanToIdMap = new Map<String, Id>();
        for ( Pricebook2 pb : [ SELECT Id, Account_DistributionChannel_ExtID__c
                                  FROM Pricebook2
                                 WHERE SAP_Id__c in :acctSapIdSet
                                 LIMIT :System.Limits.getLimitQueryRows() ] ) {
            disChanToIdMap.put( pb.Account_DistributionChannel_ExtID__c, pb.Id );
        }
        
        Map<String, Account> updateAcctMap = new Map<String, Account>();
        Map<String, Pricebook2> taPbMap = new Map<String, Pricebook2>();
        Map<String, Pricebook2> fgPbMap = new Map<String, Pricebook2>();
        List<Pricebook2> allPbs=new List<Pricebook2>();
        updateAccountPriceBook(strContext,fgPbMap,taPbMap,disChanToIdMap,updateAcctMap);

        if ( (fgPbMap != null) && !fgPbMap.isEmpty() ) {
            /* we upsert because both new and updated price books are stored in the map */
            Database.upsert( fgPbMap.values(), Pricebook2.fields.Id, false );
            for ( Pricebook2 fgPb : fgPbMap.values() ) {
                updateAcctMap.get(fgPb.SAP_Id__c).put( 'Pricebook_FinishedGoods__c', fgPb.Id );
                allPbs.addAll( fgPbMap.values() );
            }
        }

        if ( (taPbMap != null) && !taPbMap.isEmpty() ) {
            /* we upsert because both new and updated price books are stored in the map */
            Database.upsert( taPbMap.values(), Pricebook2.fields.Id, false );
            for ( Pricebook2 taPb : taPbMap.values() ) {
                updateAcctMap.get(taPb.SAP_Id__c).put( 'Pricebook_TradeAssets__c', taPb.Id );
                allPbs.addAll( taPbMap.values() );
            }
        }

        Database.update( updateAcctMap.values(), false );
        
        Set<Id> pbIds = new Set<Id>();
        for(Pricebook2 itr :allPbs){
            pbIds.add(itr.Id);
        }
        /* if price books were created/updated, send them for basket management */
        if ( (pbIds != null) && !pbIds.isEmpty() ) {
            PriceBookServices.addBasketToPriceBooks(pbIds,true);
            //PriceBookServices.addBasketToPriceBooks(allPbs,true);
        }
    }
    

    /**
     *  @name           updateRecordType
	     *  @description    Changes record type on accounts created by the CPI Integration
     *                    user to the 'Customer (SAP)' record type; called before insert.
     *  @param          List<Account> triggerNew - inserted accounts
     */
    public static void updateRecordType(List<Account> triggerNew) {
        for ( Account acct : triggerNew ) {
            if ( UserInfo.getName() == system.label.SYS_CPI_Integration ) {
                acct.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
            }
        }
    }
    
    /**
     *  @name           DataTeamupdateRecordType
     *  @description    Changes record type on accounts created by the 'Enable_Account_SAP_ID' Permission user
     *                    user to the 'Customer (SAP)' record type; called after insert.
     *  @param          List<Account> triggerNew - inserted accounts
     */
    public static void DataTeamupdateRecordType(List<Account> triggerNew, Map<Id, Account> oldMap) {
         // Check if the current user has the custom permission
    Boolean hasPermissionSet = FeatureManagement.checkPermission('Enable_Account_SAP_ID');
        // Get the current user's profile name
    Profile userProfile = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId()];
    // Check if the user's profile is 'NCP ISAR'
    Boolean isISARProfile = userProfile.Name == 'NCP ISAR';
 
        for ( Account acct : triggerNew ) {
            // The record type is updated if the user is the CPI integration user
        	// OR if the user has the permission set AND the account is 'Prospect Account' and 'Onboarding in Process'
        	 Account oldAcc = oldMap.get(acct.Id);
 
            if ((oldAcc.SAP_Ext_ID__c != acct.SAP_Ext_ID__c && acct.SAP_Ext_ID__c != null) &&(hasPermissionSet && isISARProfile && (acct.Account_Type__c == 'Onboarding in Process' || acct.Account_Type__c == 'Prospect Account' || acct.Account_Type__c == 'Under ISAR Review' || acct.Account_Type__c == 'Non-SAP Account'||  acct.Account_Type__c == 'SAP Account'))) {
                acct.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_SAP').getRecordTypeId();
                acct.Account_Type__c = 'SAP Account';
            }
        }
    }
    /* Method Name- deleteRelatedAccountBillTo
    *  Description - This method helps in deleting the related account(Bill To) record.
    *                And same wil be replaced by distributor record type on onboarded account by SAP.
    */
    @future
    public static void deleteRelatedAccountBillTo(Id accId){
       List<Id> deleteItems =new List<Id>();
        try{
            Id RelAcc_BillTo_RTId = Schema.SObjectType.Related_Account__c.getRecordTypeInfosByDeveloperName().get('NCP_Onboarding_Bill_To').getRecordTypeId();
        For(Related_Account__c relAcc : [SELECT Id, RecordTypeId, Primary_Account__c FROM Related_Account__c Where RecordTypeId = :RelAcc_BillTo_RTId and Primary_Account__c = :accId])
        {
            deleteItems.Add(relAcc.Id);
        }
        if(!deleteItems.IsEmpty()){
            Database.delete(deleteItems);
        }
        }
        Catch(Exception e){
            System.debug('##Exception in Account Service class in deleteRelatedAccountBillTo Method'+e);
        }
    }
    
    /**
     *  @name           replaceRAPlaceHolders, replaceRAPlaceHoldersUpdate
     *  @author         Vinod Puvvada
     *  @description    Helper method used in Account trigger to replace the Related Account Placeholders 
                        on Related Account Records.
     *  @param          String strContext, context of trigger
     *  @requirement    NCPSL- 2757 , Release 2.2   
     */
    public static void replaceRAPlaceHolders(List<Account> newAccounts ) 
    {
        Map<String, Id> newAccSAPIds = new Map<String, Id>();
        Map<String, Related_Account__c> sapIdWithRA = new Map<String, Related_Account__c>();
        List<Related_Account__c> reqRelAccs = new List<Related_Account__c>();
        set<String> stringFrame = new set<String>();
        String daSAPId = '';
        String daLikeString = '';
        Account  rAPlaceHolderAcc;
        
        for(Account daAcc : newAccounts)
        {
            daSAPId = daAcc.SAP_Ext_Id__c;
            // Filter all the Blank SAP_Ext_Id__c and store only valid values in newAccSAPIds Map
            if( String.isNotBlank( daSAPId ) )
            {
                daLikeString = '%+' + daSAPId + '+%';
                stringFrame.add(daLikeString);
                newAccSAPIds.put(daSAPId, daAcc.Id);  
            }
        }

        //Get Related Account Placeholder from Custom Label
        String rAPlaceHolderName = System.Label.Related_Account_Placeholder;
        
        
        try{
            // Get Account Record Id from Salesforce Database based on the Custom Label Name
            if(String.isNotBlank(rAPlaceHolderName))
            {
                rAPlaceHolderAcc = [SELECT Id, SAP_Ext_ID__c FROM ACCOUNT WHERE SAP_Ext_ID__c = :rAPlaceHolderName Limit 1]; 
            }
            
            if( !stringFrame.isEmpty() && rAPlaceHolderAcc.Id <> null)
            {
                for( Related_Account__c daRAcc: [SELECT Id, SAP_Ext_Id__c,Related_Account__c from Related_Account__c WHERE SAP_Ext_Id__c LIKE :stringFrame AND Related_Account__c =:rAPlaceHolderAcc.Id ] )
                {
                    sapIdWithRA.put(daRAcc.SAP_Ext_Id__c, daRAcc);            
                }
            }

            
            //Call Method NCP_Related_Account_Services.getMapRIdTORA to get a Map of SAP Id with List RA Records
            Map<String, List<Related_Account__c>> reqRelAccsMap = NCP_Related_Account_Services.getMapRIdTORA( sapIdWithRA.values() );
            
            if(!reqRelAccsMap.isEmpty())
            {
                reqRelAccs =AccountServices.assignAccIdToRA( reqRelAccsMap, newAccSAPIds );
            }
            
            if( !reqRelAccs.isEmpty())
            {
                Database.upsert(reqRelAccs,false);
                
            }
            
        }catch(Exception e)
        {
            System.debug('Exception Occured in AccountServices.replaceRAPlaceHolders Class' +e.getMessage());
            
        }
        
    }
    
    
     /*
* This Method *assignAccIdToRA* Check whether the Account Records are Exists, if yes assign the Account Ids to respective 
Related_Account__c field in RA Record and returns the Map of Ids with RA Records Map
*/
    public static List<Related_Account__c> assignAccIdToRA(Map<String, List<Related_Account__c>> reqRelAccs, Map<String, Id> reqAccountMap ) 
    {
        List<Related_Account__c> doUpdateRecs = new List<Related_Account__c>();
        if(!reqAccountMap.isEmpty())
        {
            for(String daSAPId : reqRelAccs.keySet())
            {
                if(reqAccountMap.keySet().contains( daSAPId ))
                {
                    for(Related_Account__c daRelAcc : reqRelAccs.get(daSAPId))
                    {
                        //Assigning the Respective Account Id in RA record
                        daRelAcc.Related_Account__c = reqAccountMap.get(daSAPId);
                        doUpdateRecs.add(daRelAcc);
                    }
                }
            }
        }
        return doUpdateRecs;
    }
    
    
/* This Method will check the Account Records old SAP Id is Null or not, if Not Null , then it query the respective
 Related Account Records and reprocess them by updating for Related Account Check*/     
    public static void replaceRAUpdateDelete(Map<Id, Account> oldAccInstances , List<Account> newAccounts, System.TriggerOperation triggerEvent ) 
    {

        String daLikeString                         =   '';
        Boolean bFlag                               =   false;
        String oldSAPId                             =   '';
        String newSAPId                             =   '';
        set<String> stringFrame                     =   new set<String>();

        // Collect all SAP_Ext_Id__c change values from the below for loop

        switch on triggerEvent 
        {
            when AFTER_UPDATE {
                for( Account daAcc : newAccounts)
                {
                    oldSAPId = oldAccInstances.get( daAcc.Id ).SAP_Ext_Id__c ;
                    newSAPId = daAcc.SAP_Ext_ID__c;
                    bFlag    = (( String.isNotBlank(oldSAPId)) && ( oldSAPId <> newSAPId ));
                    
                    if( bFlag )
                    {
                        daLikeString = '%+' + oldSAPId + '+%';
                        stringFrame.add(daLikeString);
                    }
                }
            }
            when else {
                // ### AFTER DELETE MODE ###
                //Set the Boolean static Variable to True to By Pass the CPI Integration User 
                //Check in RA Trigger
                AccountToRATriggerCall.accountToRACall = True;
                
                for( Account daAcc : oldAccInstances.Values())
                {
                    oldSAPId = daAcc.SAP_Ext_Id__c ;
                    bFlag    = String.isNotBlank(oldSAPId);

                    if( bFlag )
                    {
                        daLikeString = '%+' + oldSAPId + '+%';
                        stringFrame.add(daLikeString);
                    }
                }
            }
            
        }
        
        // Call the RA Records Null creator
        updateRAsToNull(stringFrame);
        
    }
    
    // This Method will update the Related Account Records Related_Account__c value to Null
    public static void updateRAsToNull(set<String> stringFrame)
    {
        
        Map<String, Related_Account__c> sapIdWithRA =   new Map<String, Related_Account__c>();
        try
        {
            //Query the RA Records as per the Old SAP_Ext_Id__c and reset the Related_Account__c field Value
            if( !stringFrame.isEmpty() )
            {
                for( Related_Account__c daRAcc: [SELECT Id, SAP_Ext_Id__c,Related_Account__c from Related_Account__c WHERE SAP_Ext_Id__c LIKE :stringFrame ] )
                {
                    daRAcc.Related_Account__c = null;
                    sapIdWithRA.put(daRAcc.SAP_Ext_Id__c, daRAcc);
                    
                }
            }  
            
            // This Update will automatically call the NCP_Related_Account_Services class for reprocessing RA Logic
            if(!sapIdWithRA.values().isEmpty())
            {
                Database.update(sapIdWithRA.values());
            }
            
        }catch( Exception e)
        {
            System.debug('Exception Occured in AccountServices.replaceRAPlaceHoldersUpdate Class' +e.getMessage());
        }
    }
    
    // This Method will handle price book creation/update when Account is being updated from SAP.
    public static void updateAccountPriceBook(String strContext,Map<String, Pricebook2> fgPbMap,Map<String, Pricebook2> taPbMap,Map<String, Id> disChanToIdMap,Map<String, Account> updateAcctMap)
    {
        
        Map<String, Related_Account__c> sapIdWithRA =   new Map<String, Related_Account__c>();
        try
        {
        /* loop through the list of new Accounts, compare to the old, and create
             new or update existing price book as applicable */
        Account oldAcct;
        for ( Account acct : (List<Account>)Trigger.new ) {
            /* check if updating to see if SAP ID comparison is required */
            oldAcct = (strContext != 'Update') ? null : (Account)Trigger.oldMap.get(acct.Id);

            // Below future method will be called to delete related account Bill To created before onboarding of account.
            //  // removed and moved to new method as part of NCPSL-23271
            /*if ( (acct.SAP_Ext_ID__c != null) && (strContext == 'Update') &&
                    ( (oldAcct.SAP_Ext_ID__c == '') || (oldAcct.SAP_Ext_ID__c == null) ) ) {
                AccountServices.deleteRelatedAccountBillTo(acct.Id);
            }*/
            accountTypeUpdate(acct, strContext, oldAcct, updateAcctMap);
              // Added condition && acct.NCP_Representative_Account__c==true && as part of NCPSL-23271
            if ( (acct.SAP_Ext_ID__c != null) && acct.NCP_Representative_Account__c==true &&
                    ( ( (strContext == 'Insert') && (UserInfo.getName() == System.Label.SYS_CPI_Integration) ) ||
                    ( (strContext == 'Update') && (acct.SAP_Ext_ID__c != oldAcct.SAP_Ext_ID__c) ) ) ) {
                createFbAndTgMap( acct,  fgPbMap, taPbMap, disChanToIdMap);
                
            }
        }
        }catch( Exception e)
        {
            System.debug('Exception Occured in AccountServices.replaceRAPlaceHoldersUpdate Class' +e.getMessage());
        }
    }
     //added as part of NCPSL-23271
    public static void processOnboardingCleanup(List<Account> newList, Map<Id, Account> oldMap) {
    for (Account acct : newList) {
        Account oldAcct = (oldMap != null) ? oldMap.get(acct.Id) : null;

        // Logic specifically for when an SAP ID is first populated
        if (acct.SAP_Ext_ID__c != null && oldAcct != null && 
           (oldAcct.SAP_Ext_ID__c == '' || oldAcct.SAP_Ext_ID__c == null)) {
            
            AccountServices.deleteRelatedAccountBillTo(acct.Id);
        }
    }
    }
    
    public static void accountTypeUpdate(Account acct, String strContext,Account oldAcct, Map<String, Account> updateAcctMap){
        if( (acct.SAP_Ext_ID__c != null) &&
           ( ( (strContext == 'Insert') && (UserInfo.getName() == System.Label.SYS_CPI_Integration) ) ||
            ( (strContext == 'Update') && (acct.SAP_Ext_ID__c != oldAcct.SAP_Ext_ID__c || acct.Account_Type__c != 'SAP Account') ) ) ) {
                /* create Account to update with IDs of created price books */ 
                updateAcctMap.put( acct.SAP_Ext_ID__c, new Account(
                    Id = acct.Id,
                    Account_Type__c = acct.Order_Block__c ? 'Onboarding in Process' : 'SAP Account'
                ) );
            }
    }
    
    public static void createFbAndTgMap(Account acct, Map<String, Pricebook2> fgPbMap,Map<String, Pricebook2> taPbMap,Map<String, Id> disChanToIdMap){
        
        /* add finished goods price book with existing ID if account already
has a finished goods price book */
        if ( disChanToIdMap.keySet().contains( acct.SAP_Ext_ID__c + '+FG' ) ) {
            fgPbMap.put( acct.SAP_Ext_ID__c, new Pricebook2(
                Id = disChanToIdMap.get( acct.SAP_Ext_ID__c + '+FG' ),
                SAP_Id__c = acct.SAP_Ext_ID__c
            ) );
        } else {
            fgPbMap.put( acct.SAP_Ext_ID__c, new Pricebook2(
                Name = acct.SAP_Ext_ID__c + 'FG',
                IsActive = true,
                Account_DistributionChannel_ExtID__c = acct.SAP_Ext_ID__c + '+FG',
                SAP_Id__c = acct.SAP_Ext_ID__c
            ) );
        }
        
        /* add trade assets price book with existing ID if account already
has a trade assets price book */
        if ( disChanToIdMap.keySet().contains( acct.SAP_Ext_ID__c + '+TA' ) ) {
            taPbMap.put( acct.SAP_Ext_ID__c, new Pricebook2(
                Id = disChanToIdMap.get( acct.SAP_Ext_ID__c + '+TA' ),
                SAP_Id__c = acct.SAP_Ext_ID__c
            ) );
        } else {
            taPbMap.put( acct.SAP_Ext_ID__c, new Pricebook2(
                Name = acct.SAP_Ext_ID__c + 'TA',
                IsActive = true,
                Account_DistributionChannel_ExtID__c = acct.SAP_Ext_ID__c + '+TA',
                SAP_Id__c = acct.SAP_Ext_ID__c
            ) );
        }
    }
    //Generating Data upon changing brand value on Account to SAP Via Mulesoft  
    public static void generateMG5BrandData(Map<Id, Account> oldAccountVal, Map<Id, Account> newAccountVal) {
        if(isMG5Executing) {
            isMG5Executing = false;
            List<String> oldBrandList = new List<String>();
            List<String> newBrandList = new List<String>();
            List<Account> accountList = new List<Account>();
            
            for(Account eachAccount: oldAccountVal.values()) {
                if(eachAccount.Brands__c != null) {
                    String brandStr = eachAccount.Brands__c;
                    oldBrandList = brandStr.split(NCPConstants.COMMA);
                }
            }
            
            for(Account eachAccount: newAccountVal.values()) {
                if(eachAccount.Brands__c != null) {
                    String brandStr = eachAccount.Brands__c;
                    newBrandList = brandStr.split(NCPConstants.COMMA);
                }
            }
            
            for(Account eachAccount: newAccountVal.values()) {
                if(((oldAccountVal.get(eachAccount.Id).Brands__c != eachAccount.Brands__c) ||
                    (oldAccountVal.get(eachAccount.Id).SAP_Ext_ID__c != eachAccount.SAP_Ext_ID__c) ||
                    (oldAccountVal.get(eachAccount.Id).Approved_For_Frapp__c != eachAccount.Approved_For_Frapp__c)) && 
                   (eachAccount.Banner__c != NCPConstants.BANNER)) {
                       String newBrandValue = NCPConstants.EMPTY_STRING;
                       String brandDetail = NCPConstants.EMPTY_STRING;
                       if(oldAccountVal.get(eachAccount.Id).Brands__c != eachAccount.Brands__c && eachAccount.SAP_Ext_ID__c != NULL) {
                           for(String eachNewBrand: newBrandList) {
                               if(!oldBrandList.contains(eachNewBrand)) {
                               
                               //Commented Teavana as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                   if(eachNewBrand == NCPConstants.BR_TEAVANA) {
                                       newBrandValue += NCPConstants.BR_0005 + NCPConstants.MGCREATE;
                                   } else if(eachNewBrand == NCPConstants.BR_SBUX) {
                                       newBrandValue += NCPConstants.BR_0004 + NCPConstants.MGCREATE;
                                   } 
                                   
                                   //Commented SBC as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                     else if(eachNewBrand == NCPConstants.BR_SBC) {
                                       newBrandValue += NCPConstants.BR_0007 + NCPConstants.MGCREATE;
                                   }
                               }    
                           }
                           
                           for(String eachOldBrand: oldBrandList) {
                               if(!newBrandList.contains(eachOldBrand)) {
                               
                               //Commented Teavana as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                     if(eachOldBrand == NCPConstants.BR_TEAVANA) {
                                         newBrandValue += NCPConstants.BR_0005 + NCPConstants.MGDELETE;
                                   } else if(eachOldBrand == NCPConstants.BR_SBUX) {
                                         newBrandValue += NCPConstants.BR_0004 + NCPConstants.MGDELETE;
                                   }         
                                   //Commented Teavana as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                     else if(eachOldBrand == NCPConstants.BR_SBC) {
                                       newBrandValue += NCPConstants.BR_0007 + NCPConstants.MGDELETE;
                                   }
                               }  
                           }
                       }
                       
                       if(oldAccountVal.get(eachAccount.Id).SAP_Ext_ID__c != eachAccount.SAP_Ext_ID__c && eachAccount.SAP_Ext_ID__c != NULL) {
                           for(String eachNewBrand: newBrandList) {
                           //Commented Teavana as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                 if(eachNewBrand == NCPConstants.BR_TEAVANA) {
                                   newBrandValue += NCPConstants.BR_0005 + NCPConstants.MGCREATE;
                               } else if(eachNewBrand == NCPConstants.BR_SBUX) {
                                  newBrandValue += NCPConstants.BR_0004 + NCPConstants.MGCREATE;
                               } 
                               
                               //Commented SBC as a part of NCPSL-21755; Uncommented as part of NCPSL-24254
                                 else if(eachNewBrand == NCPConstants.BR_SBC) {
                                   newBrandValue += NCPConstants.BR_0007 + NCPConstants.MGCREATE;
                               }
                           }
                       }
                       
                       if(oldAccountVal.get(eachAccount.Id).Approved_For_Frapp__c != eachAccount.Approved_For_Frapp__c) {
                           if(eachAccount.Approved_For_Frapp__c != FALSE) {
                               newBrandValue += NCPConstants.FRAPP_CREATE; 
                           } else  if(eachAccount.Approved_For_Frapp__c != TRUE) {
                               newBrandValue += NCPConstants.FRAPP_DELETE; 
                           } 
                       }
                       
                       if(oldAccountVal.get(eachAccount.Id).SAP_Ext_ID__c != eachAccount.SAP_Ext_ID__c && eachAccount.SAP_Ext_ID__c != NULL) {
                           if(eachAccount.Approved_For_Frapp__c != FALSE) {
                               newBrandValue += NCPConstants.FRAPP_CREATE; 
                           } 
                       }
                       
                       brandDetail = newBrandValue.removeEnd(NCPConstants.COMMA);
                       eachAccount.Brands_SAP_Details__c = brandDetail;
                       eachAccount.Sales_Org__c = NCPConstants.SALES_ORG;
                       eachAccount.Distribution_Channel__c = NCPConstants.DIST_CHANNEL;
                   }
            }
        }
    }
    
    public static void generateMG5CustomerGroupData(Map<Id, Account> oldAccountVal, Map<Id, Account> newAccountVal) {
        List<Account> accountList = new List<Account>();
        for(Account eachAccount: newAccountVal.values()) {
            if((oldAccountVal.get(eachAccount.Id).Customer_Group_Three__c != eachAccount.Customer_Group_Three__c) && 
               (eachAccount.Customer_Group_Three__c == NCPConstants.CUSTOMER_GROUP) && (eachAccount.Banner__c == NCPConstants.BANNER)) {
                   Account objAccount = new Account();
                   objAccount.Id = eachAccount.Id;
                   objAccount.PB_Assignment_Status__c = NCPConstants.SUCCESSFULL;
                   objAccount.PB_Assignment_Date__c = DateTime.now();
                   accountList.add(objAccount);
               }
        }
        if(!accountList.isEmpty()) {
            update accountList;
        }
    }
     Public static void SaleOrgAndDistChannelUpdation(List<Account> AccList)
    {   
        List<String> Dist_Chan08=new list<string>(Label.DistChannel_08.split(','));
        List<String> Dist_Chan09=new list<string>(Label.DistChannel_09.split(','));
        List<String> Dist_Chan10=new list<string>(Label.DistChannel_10.split(','));
        List<String> Dist_Chan13=new list<string>(Label.DistChannel_13.split(','));
     
        For(Account acc:AccList){
            if(acc.Brands__c!=null)
            {
                
                List<string>selectedBrand=acc.Brands__c.split(';');
                Set<String> UniqueselectedBrand=new Set<String>();
                acc.Sales_Org__c='US03';
                UniqueselectedBrand.add('06');
                
                for(String brand:selectedBrand)
                {
                    if( Dist_Chan08.Contains(brand))
                    {
                        UniqueselectedBrand.add('08');
                    }
                       
                    if( Dist_Chan09.Contains(brand)){
                         UniqueselectedBrand.add('09');
                       }
                    if( Dist_Chan10.Contains(brand)) {
                            UniqueselectedBrand.add('10');
                         }
                    if( Dist_Chan13.Contains(brand)){                
                               UniqueselectedBrand.add('13');
                          }
                }
            
            acc.Dist_Channel__c=string.join(new List<String>(UniqueselectedBrand),';');
             
            } 
            else{
                 acc.Dist_Channel__c=null;
                //acc.Sales_Org__c=null;
             
            }
        }
     
            
}
 //This method is Added as part of NCPSL-23571,is used to send an email notification to the Digital Team when an Account is submitted for onboarding and a SAP ID is created, or when the Master Data Team updates the SAP ID details.
public static void SentEmailToDigitalTeam(List<Account> accList, Map<Id, Account> oldMap) {
   
       try {
    List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

    OrgWideEmailAddress owea = !Test.isRunningTest()
    ? [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = :NPS_SALESFORCE_ADMIN LIMIT 1]
        : new OrgWideEmailAddress();

    EmailTemplate emailTemplate = [
        SELECT Id, HtmlValue, Name, Subject 
        FROM EmailTemplate 
        WHERE DeveloperName = 'NDRAccountDigitalTeamMailTemplate' 
        LIMIT 1
    ];

    String recipient = Label.Digital_Team_Mail_Address;

    // Prepare Banner label map
    Map<String, String> bannerMap = new Map<String, String>();
    for (Schema.PicklistEntry entry : Account.Banner__c.getDescribe().getPicklistValues()) {
        bannerMap.put(entry.getValue(), entry.getLabel());
    }

    for (Account acc : accList) {
        Account oldAcc = oldMap.get(acc.Id);

        // Only proceed if SAP ID was newly added
        if (oldAcc.SAP_Ext_ID__c == null && acc.SAP_Ext_ID__c != null) {
            String bannerLabel = acc.Banner__c != null ? bannerMap.get(acc.Banner__c) : '';
            String accountUrl = URL.getOrgDomainURL().toExternalForm() + '/lightning/r/Account/' + acc.Id + '/view';
            String accountLink = '<a href="' + accountUrl + '">' + acc.Name + '</a>';

            // Prepare token replacements
            Map<String, String> tokenMap = new Map<String, String>{
    '{Account.SFID}' => acc.SF_12_Ext_Id__c != null ? acc.SF_12_Ext_Id__c : '',
    '{Account.Name}' => accountLink != null ? accountLink : '',
    '{Account.SAP_Ext_ID__c}' => acc.SAP_Ext_ID__c != null ? acc.SAP_Ext_ID__c : '',
    '{Account.ShippingStreet}' => acc.ShippingStreet != null ? acc.ShippingStreet : '',
    '{Account.ShippingCity}' => acc.ShippingCity != null ? acc.ShippingCity : '',
    '{Account.ShippingState}' => acc.ShippingState != null ? acc.ShippingState : '',
    '{Account.ShippingPostalCode}' => acc.ShippingPostalCode != null ? acc.ShippingPostalCode : '',
    '{Account.ShippingCountry}' => acc.ShippingCountry != null ? acc.ShippingCountry : '',
    '{Account.Banner__c}' => bannerLabel != null ? bannerLabel : '',
    '{{Account.Pricing_Notes__c}}' => acc.Pricing_Notes__c != null ? acc.Pricing_Notes__c : ''
};


            String htmlBody = emailTemplate.HtmlValue;
            String subject = emailTemplate.Subject;

            for (String token : tokenMap.keySet()) {
                htmlBody = htmlBody.replace(token, tokenMap.get(token));
                subject = subject.replace(token, tokenMap.get(token));
            }

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{recipient});
            
            email.setOrgWideEmailAddressId(owea.Id);
            email.setSubject(subject);
            email.setHtmlBody(htmlBody);
            email.setSaveAsActivity(false);

            if (acc.CSF_Submitted_Email__c != null) {
                email.setCcAddresses(new List<String>{acc.CSF_Submitted_Email__c});
            }
              else{
                email.setCcAddresses(new List<String>{UserInfo.getUserEmail()});
            }

            emails.add(email);
        }
    }

    if (!emails.isEmpty()) {
        Messaging.sendEmail(emails);
    }

} catch (Exception e) {
    System.debug('Email sending failed: ' + e.getMessage());
}
 }

    // This method is added as part of NCPSL-24002, is used to sync between the SAP Account status and NPS Account status for CPI Integration user
public static void SyncSAPandNPSStatus(List<SObject> newList, Map<Id, SObject> oldMap) {
    // Get running user details
    User currentUser = [SELECT Id, Name, Profile.Name FROM User WHERE Id = :UserInfo.getUserId()];

    // Check if running user matches BOTH username and profile
    if (Test.isRunningTest() || (currentUser.Name == 'CPI Integration' && currentUser.Profile.Name == 'Integration')) {
        
        List<Account> accountsToUpdate = new List<Account>();

        for (SObject sobj : newList) {
            Account acc = (Account) sobj;
            Account oldAcc = (Account) oldMap.get(acc.Id);
            
            // Null safety for oldAcc
            if (oldAcc == null) continue;

            // Skip if SAP status is blank
            if (String.isBlank(acc.Account_Status__c)) continue;

            String expectedNCPStatus;
            // Only update if status is Active or Inactive
            if (acc.Account_Status__c == 'Active') {
                expectedNCPStatus = 'Active';
            } else if (acc.Account_Status__c == 'Inactive') {
                expectedNCPStatus = 'Terminated';
            } else {
                expectedNCPStatus = null;
            }

            // Update only if SAP Account Status changed OR NCP Account Status is not as expected
            if (expectedNCPStatus != null &&
                (acc.Account_Status__c != oldAcc.Account_Status__c ||
                 acc.NCP_Account_Status__c != expectedNCPStatus)) {
                accountsToUpdate.add(new Account(Id = acc.Id, NCP_Account_Status__c = expectedNCPStatus));
            }
        }

        // Perform DML only if there are updates
        if (!accountsToUpdate.isEmpty()) {
            try {
                update accountsToUpdate;
            } catch (DmlException e) {
                System.debug('Error updating NCP Account Status: ' + e.getMessage());
            }
        }
    } else {
        //System.debug('Sync skipped: Running user does not match CPI Integration criteria.');
    }
}
    
}