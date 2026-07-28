/*
 * @author          Vinod Puvvada
 * @date Created    09rd July, 2020
 * @requirement     NCPSL- 2757 , Sprint Release 2.2
 * @description     This Class is created for to assign the exact Account Id to Related Account's Record Related_Account__c Field
 * 					as per the composite key SAP_Ext_Id__c which lives on RA Record and comes from SAP, If there is no valid Account exists,
 * 					then it will assign a Related Account Placeholder for Reference.
 */
public without sharing class NCP_Related_Account_Services 
{
    public static void checkForRelated_Account_SAP_Ext_ID(List<Related_Account__c> newRelatedAccs)
    {
        
        Map<String, List<Related_Account__c>> reqRelAccs = new  Map<String, List<Related_Account__c>>();
        Map<String, List<Related_Account__c>> nonExistingAccIdToRAs = new Map<String, List<Related_Account__c>>();
        Map<String, Id> reqAccountMap = new Map<String, Id>();
        
        try
        {
            /** Get Map of RId To Related Account Record**/
            reqRelAccs = getMapRIdTORA( newRelatedAccs );
            
            /** Only Allowing the RA Records SAP_Ext_ID__c is not Blank **/  
            if(!reqRelAccs.isEmpty())
            {
                // Get Matching Account Records Based on the SAP Ext Id from Method *getAccountRecords*
                reqAccountMap = getAccountRecords( reqRelAccs.keySet() );
            }   
            
            // Check whether the Account Records are Exists, if yes assign the Account Ids to respective 
            // Related_Account__c field in RA Record
            nonExistingAccIdToRAs = assignAccIdToRA( reqRelAccs, reqAccountMap );
            
            
            //Get Related Account Placeholder from Custom Label
            String rAPlaceHolderName = System.Label.Related_Account_Placeholder;
            
            Account rAPlaceHolderAcc;
            // Get Account Record Id from Salesforce Database based on the Custom Label Name
				
            if(String.isNotBlank(rAPlaceHolderName))
            {
                rAPlaceHolderAcc = [SELECT Id, SAP_Ext_ID__c FROM ACCOUNT WHERE SAP_Ext_ID__c = :rAPlaceHolderName Limit 1];
            }
                
			if(!nonExistingAccIdToRAs.isEmpty()  && rAPlaceHolderAcc != null)	
            {
                for(String daSAPId : nonExistingAccIdToRAs.keySet())
                {
                    for(Related_Account__c daRelAcc : nonExistingAccIdToRAs.get(daSAPId))
                    {
                        //Assigning the Related Account Place Holder Account Id in RA record
                        daRelAcc.Related_Account__c = rAPlaceHolderAcc.Id;
                    }
                }
            }
        }catch(Exception e)
        {System.debug('Exception e:'+e);
        }
        
    }
    
    /*
* This Method *assignAccIdToRA* Check whether the Account Records are Exists, if yes assign the Account Ids to respective 
Related_Account__c field in RA Record and returns non Existing Account Ids with RA Records Map
*/
    public static Map<String, List<Related_Account__c>> assignAccIdToRA(Map<String, List<Related_Account__c>> reqRelAccs, Map<String, Id> reqAccountMap ) 
    {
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
                    }
                    //Remove the Assigned SAP Ids from Map, once after Assignment to RA Record
                    reqRelAccs.remove( daSAPId );
                }
            }
        }
        return reqRelAccs;
    }
    
    /*
* This Method wil extracts Related SAP Ext Id from Composite Key -- SAP_Ext_Id__c and returns the Map of RId to RA Record
*/
    public static Map<String, List<Related_Account__c>> getMapRIdTORA(List<Related_Account__c> newRelatedAccs) {
        
        Map<String, List<Related_Account__c>> reqRelAccsMap = new  Map<String, List<Related_Account__c>>();
        for(Related_Account__c relAcc : newRelatedAccs)
        {
            String relAccSAP_Ext_Id = relAcc.SAP_Ext_ID__c;
            
            // Getting the Middle Value from Composite Key for eg: 'SAPId+ RId+ RE'
            relAccSAP_Ext_Id = relAccSAP_Ext_Id.substringAfter('+');
            relAccSAP_Ext_Id = relAccSAP_Ext_Id.substringBefore('+');
            relAccSAP_Ext_Id = relAccSAP_Ext_Id.deleteWhitespace();
            
            if(String.isNotBlank( relAccSAP_Ext_Id ))
            {
                if ( reqRelAccsMap.keySet().contains( relAccSAP_Ext_Id ) ) 
                {
                    reqRelAccsMap.get( relAccSAP_Ext_Id ).add( relAcc );
                } else {
                    reqRelAccsMap.put( relAccSAP_Ext_Id, new List<Related_Account__c>{ relAcc } );
                }
            }
        }
        
        return reqRelAccsMap;
    }
    
    /*
* This Method wil returns Account Records based on the given set of SAP Ext Ids
*/
    public static Map<String, Id> getAccountRecords(set<String> sapExtIdKeySet) 
    {
        String daSapKey='';
        Map<String, Id> reqAccountMap = new Map<String, Id>();
        for(Account acc: [SELECT Id, SAP_Ext_ID__c FROM Account WHERE SAP_Ext_ID__c IN :sapExtIdKeySet])
        {
            daSapKey = acc.SAP_Ext_ID__c;
            reqAccountMap.put(daSapKey.deleteWhitespace(), acc.Id);
        }
        return reqAccountMap;
    }    
    
}
