/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : March 28th, 2024
* Class Name      : AccountOnboardingTrackerCallout
* Summary         : This class updates Onboardingtracker Fields on Account by hitting the Api call from Mulef
********************************************************************************************************************************************************/    
public without sharing class  AccountOnboardingTrackerCallout {
    public static  Map<String, String> onboardingTrackerFieldMapping = new Map<String, String>();
     Public static String status ;  
    @AuraEnabled
    public static string updateAccountRec(String strAccountId) {
       try {
                for (Onboarding_Tracker_Field_Mapping__mdt sc : Onboarding_Tracker_Field_Mapping__mdt.getAll().values()) {
                   onboardingTrackerFieldMapping.put(sc.Onboarding_tracker_fields__c, sc.Mulesoft_Fields__c);
            }
            callMulesoftApi(strAccountId);
           }
   	   catch(exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return status;
    }
   
    public static void callMulesoftApi(String accRecordId){
            String dynamicQuery = 'SELECT ';
            for (String field : onboardingTrackerFieldMapping.KeySet()) {
                dynamicQuery += field + ', ';
            }
            dynamicQuery += 'Id,SF_12_Ext_Id__c FROM Account WHERE Id =: accRecordId';
           
            // Execute the dynamic SOQL query
            List<Account> accounts = Database.query(dynamicQuery);
            Account ac = accounts[0];
            Onbordingtracker_API__mdt credentials = [SELECT Id, client_id__c, Client_secret__c, Endpoint_URl__c FROM Onbordingtracker_API__mdt  LIMIT 1];
            String clientId = credentials.client_id__c ;
            String clientSecret = credentials.Client_secret__c;
            String endpoint = credentials.Endpoint_URl__c;
            endpoint = endpoint+ac.SF_12_Ext_Id__c;//'SF0000061044'
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('GET');
            // Set the headers
            request.setHeader('client_id', clientId);
            request.setHeader('client_secret', clientSecret);
            request.setHeader('Content-Type', 'application/json; charset=UTF-8');
           
            // Set timeout to 60 seconds (60000 milliseconds)
            request.setTimeout(60000);
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 401) { 
                throw new System.JSONException('Authorization Error');
            }
            if (response.getStatusCode() == 200) {
               		String responseBody = response.getBody();
               		System.debug('responseBody'+responseBody);
                    if(responseBody.contains('Customer Not Created')){
                        status='Customer Not Created';
                    }
                else{
                	JSONParser parser = JSON.createParser(responseBody);
               		Map<String, String> fieldValues = new Map<String, String>();
               
                // Read the JSON payload once and store the relevant data in a map
                while (parser.nextToken() != null) {
                    if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                        String fieldName = parser.getText();
                        parser.nextToken();
                        String fieldValue = parser.getText();
                        fieldValues.put(fieldName, fieldValue);
                    }
                }
               
                // Process each field mapping
                for (String mp : onboardingTrackerFieldMapping.keySet()) {
                    //System.debug('mp>>>'+mp);
                     if(mp != 'null') {
                       	
                         String fieldValue=fieldValues.get(onboardingTrackerFieldMapping.get(mp));
                            //logisticsCompletionDate //creditCompletionDate //mdSalesCompletionDate //sapIdCreatedDate
                            if(onboardingTrackerFieldMapping.get(mp) == 'SapIdCreatedDate' || onboardingTrackerFieldMapping.get(mp) == 'logisticsCompletionDate' || onboardingTrackerFieldMapping.get(mp) == 'creditCompletionDate' || onboardingTrackerFieldMapping.get(mp) == 'assignmentDate' || onboardingTrackerFieldMapping.get(mp) == 'mdSalesCompletionDate' || onboardingTrackerFieldMapping.get(mp) == 'discountDate' ) {
                                if(fieldValue != 'null')   {
                                	ac.put(mp,stringToDateTimeConverter(fieldValue));
								}
                            }
                            else if('higherCustomerNumber' == onboardingTrackerFieldMapping.get(mp) && fieldValue != 'null' ){ 
                               system.debug('Inside If Successful-->onboardingTrackerFieldMapping.get(mp)===>'+onboardingTrackerFieldMapping.get(mp)+fieldValue);
                               if(String.isNotBlank(fieldValue)){
                                  ac.put(mp,'Successful');
                                  }else{
                                  ac.put(mp,'In Progress');
                                  }
                            }
                       		else if('higherCustomerNumber' == onboardingTrackerFieldMapping.get(mp) && (fieldValue == 'null' || String.isBlank(fieldValue))){
                            	ac.put(mp,'In Progress');
                        	}
                       		else if (fieldValue != 'null' && (fieldValue == 'Completed' || fieldValue == 'true')) {
                                 ac.put(mp, 'Successful');
                            }
							else if (fieldValue == 'Not Completed' || fieldValue == 'false' ) {
                                ac.put(mp, 'In Progress');
                            }
                        	else if (fieldValue != 'null'){
                            	ac.put(mp, fieldValue);
                        	}
                       
                        }
                    
                    }
                    //System.debug('ac>>> ' + ac);
                    update ac;
                    status = 'Success';
                   }
           }
    }
    
        public static dateTime stringToDateTimeConverter(string dateTimeStr){
            
       		string dateTimeString = dateTimeStr.replace('Z', '');
        	DateTime dtValue = (DateTime) JSON.deserialize('"' + dateTimeString + '"', DateTime.class);
        	return dtValue;
    }
       
}