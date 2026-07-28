/**
* Class Name: StandardTaskServices
* Created By:Hitesh Mittal 
* Created On: 3/5/2020
* Requirement/Project Name:Sprint 1 MVP+: NCPSL-4112 
* Description:This class has two methods taskToQueue(before insert):To check if the Task type and 
  Task sub Type of Group Task object matches then accordingly assign queue to Task
  taskToQueueUpdate(before update):Checks the same as taskToQueue ,along with that checks if the 
  task type and task sub type is updated to null then assign the owner back to the one created it
*/
public without sharing class StandardTaskServices {
    private StandardTaskServices(){
        //Empty Constructor
    }
   public static final String accStr = 'Account';
   public static final String ordStr = 'Order';
   public static final String standardRecType = System.Label.Record_type_task;
   public static final String genesysRecType = System.Label.Genesys_Record_type_task; //Added as part of NCPSL-20600
   static List<NCP_Task_Owner_Config__mdt> mdtTaskOwner;
   static List<Group> groupQueue;
     
    public static void taskToQueue(List<Task> taskList, Map<id,Task> oldMapTask,String isIns){        
        //Fetching data from Metadata
        try{
            set<Id> accIDs =new set<Id>();
            mdtTaskOwner = [select Task_Type__c,TaskMeta_Sub_Type__c,Team_Assigned_To__c FROM NCP_Task_Owner_Config__mdt limit 100];
            groupQueue = [SELECT Id, Name, DeveloperName,Type FROM Group where Type='Queue' limit 100];
            //added as part of INC21274676 
            String getProfiles = [Select ProfileName__c from Bypass_Validation_Rules__mdt where DeveloperName = 'Validation_Bypass_for_Profile'].ProfileName__c;        
            List<String> profileList = getProfiles.split(',');   
            profileList.add('Technical Support');
            Id profileId=userinfo.getProfileId();
            String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
            Boolean bypass = profileList.contains(profileName);
             //added as part of INC24496000
            Boolean assignedToQASurveyCreator = false;

            
            //Added as part of NCPSL-18848
            Set<id> taskQueueownerIds = new Set<id>();  
            Map<id,String> queueOwnervsName = new Map<id,String>();
            //End
            for(Task t:tasklist){
                Id WhatIdObj = t.WhatId;
                Id OwnerTypeObj = t.ownerId;
                String recTypeName = Schema.SObjectType.Task.getRecordTypeInfosById().get(t.recordtypeid).getname();
                if(whatIdObj.getsObjectType() == Account.sObjectType && recTypeName !='Standard Task'){ 
                    accIDs.add(t.WhatId);
                }
                //Added as part of NCPSL-18848
                if(OwnerTypeObj.getsObjectType() == Group.sObjectType){
                    taskQueueownerIds.add(t.OwnerId);
                }
                //End
                //Added as part of NCPSL-22838
                //moved outside of loop as part of INC24496000
                //Boolean assignedToQASurveyCreator = false;
                if (recTypeName == 'Equipment - Customer Owned or Found' && t.Subject == 'QA Survey Trade Asset Compliance Follow Up') {
                // Fetch the QA Survey record associated with the Account
                QA_Survey__c qaSurvey = [SELECT CreatedById, Venue__c FROM QA_Survey__c WHERE Account_Name__c = :WhatIdObj LIMIT 1];
                t.OwnerId = t.OwnerId;
                t.Transfer_To_Venue__c = qaSurvey.Venue__c;
                assignedToQASurveyCreator = true;
            }  // As part of NCPSL-23885 updated from Equipment - Retire, Sell in Place, or Transfer to Equipment - Lost, Sell in Place, or Transfer
            else if (recTypeName == 'Equipment - Lost, Sell in Place, or Transfer' && t.Subject == 'QA Survey Trade Asset Compliance Follow Up') {
                // Fetch the QA Survey record associated with the Account
                QA_Survey__c qaSurvey = [SELECT CreatedById FROM QA_Survey__c WHERE Account_Name__c = :WhatIdObj LIMIT 1];
                t.OwnerId = t.OwnerId;
                assignedToQASurveyCreator = true;
            }
            
                if (!assignedToQASurveyCreator) {
                //Ended as a part of NCPSL-22838
            //Added as part of NCPSL-18848
            if(!taskQueueownerIds.isEmpty()){
                for(Group qu : groupQueue){
                    if(taskQueueownerIds.contains(qu.id)){
                        queueOwnervsName.put(qu.id,qu.Name);
                    } 
                }
            }
            //End
            //Removed and moved out side of loop as part of INC24496000
           /* if(!accIDs.isEmpty())
            {
                //added as part of INC21274676
              List<Account> accList =[select id from Account where Id IN :accIDs AND RecordType.Name != 'Customer (SAP)'  ];
                if(!accList.isEmpty())

                checkRelatedToAccount(accList,tasklist);
            }*/
            if(!groupQueue.isEmpty() && !mdtTaskOwner.isEmpty() && isIns=='Ins'){
                //Added queueOwnervsName as part of NCPSL-18848
                //Added bypass as part of INC21274676 
                assignOwnerToQueue(tasklist,groupQueue,mdtTaskOwner,queueOwnervsName,bypass);
            }}}
            //Added as part of INC24496000
           if(!accIDs.isEmpty() &&!assignedToQASurveyCreator)
            {
              List<Account> accList =[select id from Account where Id IN :accIDs AND RecordType.Name != 'Customer (SAP)' ];
                if(!accList.isEmpty())

                checkRelatedToAccount(accList,tasklist);
            }
        }catch(Exception e){
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
    
    /**
     *  @descripton These Methods are created for to check the Related To Field against the Task Type as per Business Requirement, 
     *              if any Task record not meets the criteria, then apex Validation Error will be thrown
     *  @name       doValidateWhatId, checkForRelatedToIds, getSobjectTypeValues, doValidateSobjectTypeTasks, getRecords
     *  @author     Vinod Puvvada
     *  @date       1st June, 2020
     *  @version    Release 2.2, NCPSL-8104
     *  @param      upsertedTasks    List of newly upserted Task Records, taken via Trigger.new
     */    
    public static void doValidateWhatId(List<Task> upsertedTasks){
        set<String> allowedObjects = new set<String>();
        set<String> allowedObjects_Queue_Task = new set<String>();
        set<String> allowedAccountTypes = new set<String>();
        set<String> allowedOrderTypes = new set<String>();
        
        
        /** Get Sobjects for which the Error Should be fired from a Custom Label For Standard Task **/
        String filterkey=System.Label.Authorized_Objects_For_Standard_Task;
        List<String> allSobjects=filterkey.split(',');
        String objText;
        
        for(String daObject: allSobjects)
        {
            allowedObjects.add(daObject);
        }
        
        /** Get Sobjects for which the Error Should be fired from a Custom Label for Queued Tasks**/
        String filterkeyQueue=System.Label.Authorized_Objects_For_Queued_Task;
        List<String> allSobjects_Queue=filterkeyQueue.split(',');

        
        for(String daObject: allSobjects_Queue)
        {
            allowedObjects_Queue_Task.add(daObject);
        }
        
		// Making a Function Call -- getSobjectTypeValues, which returns the Allowed Types in set<String> Format 
        objText= filterkeyQueue.containsIgnoreCase(accStr + '.') ?  accStr : '' ;
        allowedObjects_Queue_Task.add(objText);
        allowedAccountTypes = allowedObjects_Queue_Task.contains(accStr) ? getSobjectTypeValues(allowedObjects_Queue_Task, accStr + '.') : null;
        allowedObjects_Queue_Task.remove('');
        
        objText= filterkey.containsIgnoreCase(ordStr + '.') ?  ordStr : '' ;
        allowedObjects.add(objText);
        allowedOrderTypes = allowedObjects.contains(ordStr) ? getSobjectTypeValues(allowedObjects, ordStr + '.') : null;
        allowedObjects.remove('');
        
        
        try
        {
            checkForRelatedToIds( upsertedTasks, allowedAccountTypes, allowedOrderTypes, allowedObjects, allowedObjects_Queue_Task );    
        }catch(Exception e)
        {
            System.debug('An Exception Occurred in StandardTaskServices Class'+e.getMessage());
        }
    }
    
    public static void checkForRelatedToIds( List<Task> upsertedTasks, set<String> allowedAccountTypes, set<String> allowedOrderTypes, set<String> allowedObjects, set<String> allowedObjects_Queue_Task )
    { 
        List<Task> accTypeTasks = new List<Task>();
        List<Task> ordTypeTasks = new List<Task>();
        for(Task daTask:upsertedTasks)
        {
            Id WhatIdObj = daTask.WhatId;
            String whatIdApiName =String.valueOf( whatIdObj.getsObjectType() );
            String recTypeName = Schema.SObjectType.Task.getRecordTypeInfosById().get( daTask.recordTypeId ).getName();
            String taskSubj = daTask.Subject;
         // Boolean recTypeCheck = recTypeName.equalsIgnoreCase(standardRecType) ;
            Boolean recTypeCheck = standardRecType.contains(recTypeName) ;
            Boolean genesysRecTypeCheck = genesysRecType.contains(recTypeName) ;//Added as part of NCPSL-20600
            Boolean accTypeCheck = whatIdApiName.equalsIgnoreCase( accStr ) && !recTypeCheck && !genesysRecTypeCheck; //Changed as part of NCPSL-20600
            Boolean ordTypeCheck = whatIdApiName.equalsIgnoreCase( ordStr ) && recTypeCheck && !genesysRecTypeCheck; //Changed as part of NCPSL-20600
            Boolean otherSObjectsCheck = !allowedObjects.contains( whatIdApiName ) && recTypeCheck;
            Boolean otherSObjectsCheck_queueTask = !allowedObjects_Queue_Task.contains( whatIdApiName ) && !recTypeCheck && !genesysRecTypeCheck; //Changed as part of NCPSL-20600
             if( otherSObjectsCheck_queueTask )
            { 
                datask.addError( System.Label.Task_Trigger_Error_Label_For_Accounts );
            }
            if( otherSObjectsCheck )
            { 
                datask.addError( System.Label.Standard_Task_Trigger_Error_Label );
            }
            if( accTypeCheck )
            {
                /** Add Account Type Tasks to accTypeTasks List **/
                accTypeTasks.add( daTask );
            }
            if( ordTypeCheck )
            {
                /** Add Order Type Tasks to ordTypeTasks List **/
                ordTypeTasks.add( daTask );
            }
        }
        
        /* 
        * If Task's Releated To Field is Account, check for the Account Type and throw Error, if criteria not satisfied.
        */
        if( !accTypeTasks.isEmpty() ){
            doValidateSobjectTypeTasks( accTypeTasks, allowedAccountTypes, accStr );
        }
        /* 
         * If Task's Releated To Field is Order, check for the Order Type and throw Error, if criteria not satisfied.
         */
        if( !ordTypeTasks.isEmpty() ){
            doValidateSobjectTypeTasks( ordTypeTasks, allowedOrderTypes, ordStr );
        }
    }
    
    /* This method will returns set of Allowed Record Types for Both Account and Order */
    public static set<String> getSobjectTypeValues( set<String> allowedObjects, String objType )
    { 
        set<String> allowedAccTypes = new set<String>();
        String stringType;
        for(String daString : allowedObjects)
        {
            if(daString.startsWithIgnoreCase(objType))
            {   
                stringType = daString.substringAfter('.');
                allowedAccTypes.add(stringType);  
            }
        }
        
        return allowedAccTypes;
    }
    
    /* This method will check the 'Related To' Record  for Both Account and Order */
    public static void doValidateSobjectTypeTasks( List<Task> objWhatIdTasks, set<String> allowedTypes, String ObjName )
    { 
        set<Id> whatIDs =new set<Id>();
        for(Task daTask : objWhatIdTasks)
        {
            whatIDs.add(daTask.WhatId);
        }
        Map<Id, SObject> notMatchableTypeRecs = getRecords(whatIDs, allowedTypes, ObjName);
        
        /* Check For the Related To Record is not in Allowed types or not, Error will be thrown for Non Allowed Types */  
        if(!notMatchableTypeRecs.isEmpty())
        {
            for(Task daTask : objWhatIdTasks)
            {
                Id WhatIdObj = daTask.WhatId;
                String whatIdApiName =String.valueOf( whatIdObj.getsObjectType() ); 
                if(notMatchableTypeRecs.containsKey(daTask.WhatId) )
                {
                    if(whatIdApiName.equalsIgnoreCase( accStr))
                    {
                        daTask.addError( System.Label.Task_Trigger_Error_Label_For_Accounts );
                    }
                    else{
                        daTask.addError( System.Label.Standard_Task_Trigger_Error_Label );  
                    }
                }
            }
        }
    }

    /* This Method will return Map Entity as per the Allowed Types */
    public static Map<Id, SObject> getRecords( set<Id> objIds, set<String> allowedTypes, String ObjName )
    { 
        
        Map<Id, SObject> notMatchedTypeRecords = new Map<Id, SObject>();
        String typeField = ObjName.equalsIgnoreCase( accStr ) ? 'Account_Type__c' : 'Type';
        String query = 'Select Id, '+ typeField + ' From ' + ObjName +' WHERE '+ typeField +' NOT IN :allowedTypes'+' AND Id IN:objIds'; 
        notMatchedTypeRecords = new Map<Id, Sobject>(Database.query(query));
        
        return notMatchedTypeRecords;
    }    
    
    /*Method Name: checkRelatedToAccount
     * Description : This method is used to restrict the user to create a non standard task. If in relatedto field 
     * 				 a non SAP Account is selected.
	*/
    //Updated accList parameter as part of INC21274676 
    //public static Void checkRelatedToAccount(set<Id> accIDs ,List<Task> taskList){
        public static Void checkRelatedToAccount(List<Account> accList ,List<Task> taskList){
            //commented here and moved this logic to taskToQueue as part of INC21274676 
           // List<Account> accList =[select id from Account where Id IN :accIDs AND RecordType.Name != 'Customer (SAP)' ];
        if (!accList.isEmpty() && !taskList.isEmpty()) 
        {   for(Task t : taskList){
            for(Account acc:accList){
                if(acc.Id == t.WhatId){
                    t.addError(system.label.RestrictTask);
                }
            }
        }}
    }
    /*Method Name: assignOwnerToQueue
     * Description : This method is used to assign owner as queue for non standard tasks.
	*/
    //added Bypass parameter as part of INC21274676 
    public static Void assignOwnerToQueue(List<Task> taskList,List<Group> groupQueue,List<NCP_Task_Owner_Config__mdt> mdtTaskOwner, Map<id,String> queueOwnervsName, Boolean bypass){
        //Start Added as part of NCPSL-18848
        //commented here and moved this logic to taskToQueue as part of INC21274676 
       /* String getProfiles = [Select ProfileName__c from Bypass_Validation_Rules__mdt where DeveloperName = 'Validation_Bypass_for_Profile'].ProfileName__c;        
        List<String> profileList = getProfiles.split(',');   
        profileList.add('Technical Support');
        Id profileId=userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        Boolean bypass = profileList.contains(profileName);*/
        //End
        
        for(Task ts:taskList){
			//NCPLS-18848 Added change             
            if(!queueOwnervsName.isEmpty()&& queueOwnervsName.keySet().contains(ts.OwnerId) 
               && queueOwnervsName.get(ts.OwnerId) == System.Label.ISAR_Onboarding_Queue_Name
               && ts.Bypass__c == false && !bypass){
                   ts.addError( System.Label.ISAR_Queue_Validation_Error_Label);                   
               }
               //NCPSL-18451 Throwing Error 
               else if (!queueOwnervsName.isEmpty()&& queueOwnervsName.keySet().contains(ts.OwnerId) 
                  && queueOwnervsName.get(ts.OwnerId) == System.Label.Commercial_Development_Team
                  && ts.RFP_ByPass__c == false && !bypass){
                      ts.addError( System.Label.Commercial_Development_Team_Error);                   
                  }
               //END of NCPSL-18451 
                 else {
               //End
                   for(NCP_Task_Owner_Config__mdt townconf:mdtTaskOwner){
                       //Enter the loop and assign to queue 
                       if(ts.Type__c==townconf.Task_Type__c){
                           for(Group qu:groupQueue){
                               if(townconf.Team_Assigned_To__c==qu.Name){
                                   ts.OwnerId=qu.Id;
                               } 
                               }
                           }
                       }  
                 } 
        }
    }
        
    /**Created as a part of NCPSL-14828**/
    public static void updateReminderDateFSMChangeTask(List<Task> taskList){
        for(Task ts: taskList){ 
            if(ts.Subject=='FSM Change - Equipment Update'){
                ts.ReminderDateTime = datetime.newInstance(ts.ActivityDate.year(), ts.ActivityDate.month(), ts.ActivityDate.day() + 4, 8, 0, 0);
            }
        }
    }
    /** Added as part of NCPSL-13649 Release 4.0 By Souparna Bosu**/
    public static void updateTAtransferFlagTask(List<Task> lstOfTask){
        for(Task tsObj:lstOfTask){
            // As part of NCPSL-23885 updated from Equipment - Retire, Sell in Place, or Transfer to Equipment - Lost, Sell in Place, or Transfer
            if(tsObj.Type__c =='Equipment - Lost, Sell in Place, or Transfer' && tsObj.Task_Subtype__c=='Transfer'){
                tsObj.Trade_Asset_Transfer_Flag__c = true;
            }
        }
    }  
   
    
    /** End of addition for NCPSL-13649 Release 4.0 By Souparna Bosu**/
    
}