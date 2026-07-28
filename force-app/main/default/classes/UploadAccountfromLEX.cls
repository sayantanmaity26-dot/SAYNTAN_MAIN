public class UploadAccountfromLEX {
    
    @AuraEnabled  public  List<fieldWrapper> validAccList{get;set;}
    @AuraEnabled  public  List<fieldWrapper> invalidAccList {get;set;}
    //*********** NCPSL-18096 starts************//
    @AuraEnabled  public static List<string> lstsapIdPo {get;set;}
     //*********** NCPSL-18096 ends************//
    @AuraEnabled  public static List<fieldWrapper> allAccList {get;set;}
    public   Map<string,Account> mapSAPIDAccount  {get;set;}
    
    @AuraEnabled
    public static UploadAccountfromLEX insertData(String strfromlex)
    {
        allAccList = new List<fieldWrapper>();
        UploadAccountfromLEX uploadAcc=new UploadAccountfromLEX();
        List<Account> AccoutnListtoInsert = new List<Account>();       
        system.debug('@@@ strfromlex = ' + strfromlex);
        List<string> lstCusSAPId=parseJSONString(strfromlex);
        
        if(lstCusSAPId!=null && !lstCusSAPId.isEmpty())
        {           
            uploadAcc=getAccountDetails(lstCusSAPId,uploadAcc);
        }
        if(lstCusSAPId!=null && !lstCusSAPId.isEmpty())
            uploadAcc= validateAccount(lstCusSAPId,uploadAcc);
        allAccList.addAll(uploadAcc.validAccList);
        allAccList.addAll(uploadAcc.invalidAccList);
        System.debug('allAccList ---> '+ allAccList);
        
        return uploadAcc;
    }
    
    //--- Pasre the JSON string
    //*********** NCPSL-18096 starts************//
    private static List<string> parseJSONString(string strtoParse)
    {
        List<string> lstSAPID=new List<string>();
        lstsapIdPo=new List<string>();
        Map<string,string> mapSAPIDPO=new Map<string,string>();
        if(string.isNotEmpty(strtoParse))
        {
            JSONParser parser = JSON.createParser(strtoParse);
            while (parser.nextToken() != null) {
                if (parser.getCurrentToken() == JSONToken.START_OBJECT){
                    AccountInfo accnInfo = (AccountInfo)parser.readValueAs(AccountInfo.class);
                    if( string.isNotBlank(accnInfo.CustomerSAPID)  && !mapSAPIDPO.containsKey(accnInfo.CustomerSAPID)){
                        mapSAPIDPO.put(accnInfo.CustomerSAPID,accnInfo.PONumber);
                       lstsapIdPo.add(accnInfo.CustomerSAPID+'#'+accnInfo.PONumber);
                    }
            }

        }
        if(!mapSAPIDPO.isEmpty())
            {
                lstSAPID.addAll(mapSAPIDPO.keySet());
            }
        }
        //system.debug('AccountInfo lstsapIdPo: ' + lstsapIdPo);
        //system.debug('AccountInfo mapSAPIDPO: ' + mapSAPIDPO);
        //system.debug('AccountInfo mapSAPIDPO key: ' + mapSAPIDPO.keyset().size());
        return lstSAPID;
        
    }
    //*********** NCPSL-18096 Ends************//
    
    private static UploadAccountfromLEX getAccountDetails(List<string> lstCusSAPId,UploadAccountfromLEX uploadAcc)
    {
        uploadAcc.mapSAPIDAccount=new Map<string,Account>();
        uploadAcc.invalidAccList=new List<fieldWrapper>();       
        List<Account> lstAccount=[SELECT toLabel(Banner__c),toLabel(FSM__c),Id,Name,NCP_Account_Status__c,
                                  SAP_Ext_ID__c,toLabel(Segment__c),Pricebook_FinishedGoods__c,Order_Block__c,
                                  Account_Status__c
                                  FROM Account 
                                  WHERE SAP_Ext_ID__c IN :lstCusSAPId];
        if(!lstAccount.isEmpty())
        {
            for(Account objTempAcc:lstAccount)
            {
                if(!uploadAcc.mapSAPIDAccount.containsKey(objTempAcc.SAP_Ext_ID__c))
                    uploadAcc.mapSAPIDAccount.put(objTempAcc.SAP_Ext_ID__c,objTempAcc);
            }
            
        }
        
        for(string strSAPId:lstCusSAPId)
        {
            if(!uploadAcc.mapSAPIDAccount.containsKey(strSAPId))
            {
                Account objInvalidAcc=new Account();
                objInvalidAcc.SAP_Ext_ID__c=strSAPId;
                uploadAcc.invalidAccList.add(new fieldWrapper(objInvalidAcc));
            }
            
        }
        
        system.debug('invalidAccList :'+uploadAcc.invalidAccList);
        return uploadAcc;
    }
    
    private static UploadAccountfromLEX validateAccount(List<string> lstCusSAPId,UploadAccountfromLEX updateAcc)
    {
        updateAcc.validAccList=new List<fieldWrapper>();
        
        for(string strSApID:updateAcc.mapSAPIDAccount.keySet())
        {
            // Added SAP account status and Order block checking as a part of Jira #NCPSL-15839
            if(updateAcc.mapSAPIDAccount.get(strSApID).NCP_Account_Status__c=='Active' 
               && updateAcc.mapSAPIDAccount.get(strSApID).Account_Status__c=='Active' 
              && updateAcc.mapSAPIDAccount.get(strSApID).Order_Block__c== false )
            {
                  updateAcc.validAccList.add(new fieldWrapper(updateAcc.mapSAPIDAccount.get(strSApID)));
            }
            else
            {
                  updateAcc.invalidAccList.add(new fieldWrapper(updateAcc.mapSAPIDAccount.get(strSApID)));
            }
        }
        return updateAcc;
        
    }
    
    public class fieldWrapper {
        
        @AuraEnabled public ID accId{get;set;}
        @AuraEnabled public string accName{get;set;}
        @AuraEnabled public string SAPID{get;set;}
        @AuraEnabled public string accFSM{get;set;}      
        @AuraEnabled public string accBanner{get;set;}
        @AuraEnabled public string accSegment{get;set;}
        @AuraEnabled public string accNCPStatus{get;set;}
        @AuraEnabled public string accUpdateStatus{get;set;}
        @AuraEnabled public ID fgPricebookId{get;set;}
        @AuraEnabled public String SAPaccStatus{get;set;} // Added this as a part of Jira #NCPSL-15839
        @AuraEnabled public Boolean orderBlock{get;set;} // Added this as a part of Jira #NCPSL-15839
        
        public fieldWrapper(Account objAcc)
        {
            this.accId=objAcc.Id;
            this.accName=objAcc.Name;
            this.SAPID=objAcc.SAP_Ext_ID__c;
            this.accFSM=objAcc.FSM__c;
            this.accBanner=objAcc.Banner__c;
            this.accSegment=objAcc.Segment__c;
            this.accNCPStatus=objAcc.NCP_Account_Status__c;
            this.accUpdateStatus=(objAcc.NCP_Account_Status__c=='Active' && objAcc.Account_Status__c=='Active' 
              													&& objAcc.Order_Block__c== false )?'Success':'Failure';
            this.fgPricebookId=objAcc.Pricebook_FinishedGoods__c;
            this.SAPaccStatus=objAcc.Account_Status__c; // Added this as a part of Jira #NCPSL-15839
            this.orderBlock=objAcc.Order_Block__c; // Added this as a part of Jira #NCPSL-15839
            
            
        }
    } 

    //*********** NCPSL-18096 starts************//
    public class AccountInfo{
        public string CustomerSAPID;
        public string PONumber;
    }
    ////*********** NCPSL-18096 ends************//

}