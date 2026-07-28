/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : March 1st, 2023
* Class Name      : AccountDuplicateCallout
* Summary         : This class sends HTTPrequest from salesforce to mulesoft and get the HTTPresponse for Account Object from SAP to see the duplicate check in salesforce
********************************************************************************************************************************************************/            
/*
* Revision History : March 1st, 2023 Cognizant Technology Solutions IT Team (created)

*/
public class AccountDuplicateCallout {
    
    public static List<AccountDataTableWrapper> wrapperList = new List<AccountDataTableWrapper>();
    public static String jsonInput;
    public static String accRecordId;
    public static List<AccountDataTableWrapper> calloutApi() {
        try {
            List<Object> addressesList;
            List<Object> namesList;
            Map<String, Object> matchingList;
            string externalIdStr;
            Nestle_Credentials__mdt credentials = [SELECT Id, client_ID__c, Client_secret__c,End_point_url__c FROM Nestle_Credentials__mdt  LIMIT 1];
            String clientId = credentials.client_ID__c ;
            String clientSecret = credentials.Client_secret__c;
            String endpoint = credentials.End_point_url__c;
            //Http request to Mule
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('GET');
            request.setHeader('Content-Type', 'application/json;charset=UTF-8');
            request.setHeader('client_id', clientId);
            request.setHeader('client_secret', clientSecret);
            request.setBody(jsonInput);
            
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 401) { 
                throw new System.JSONException('Authorization Error');
            }
            // Handle the API response
            if (response.getStatusCode() == 200) {
                String responseBody = response.getBody();
                //System.debug('responseBody'+responseBody);
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                Integer responseListTotal = (Integer) responseMap.get('totals');
                //System.debug('responseListTotal: ' +responseListTotal);
                // Extract businessPartnerList
                List<Object> responseList = (List<Object>) responseMap.get('values');
                //System.debug('responseList: ' +responseList );
                
                // Iterate through each business partner
                if(responseListTotal != 0) {
                    for(Object resObj: responseList) {
                        Map<String, Object> tempObj = (Map<String, Object>) resObj;
                        addressesList = (List<Object>) ((Map<String, Object>) tempObj.get('businessPartner')).get('addresses');
                        externalIdStr  = (string) ((Map<String, Object>) tempObj.get('businessPartner')).get('externalId');
                        namesList = (List<Object>) ((Map<String, Object>) tempObj.get('businessPartner')).get('names');
                        matchingList= ((Map<String, Object>) tempObj.get('matchingProfile'));
                        //System.debug('matchingList: ' +matchingList);
                        Map<String, Object> matchingScores= ((Map<String, Object>)matchingList.get('matchingScores'));
                        //System.debug('matchingScores: ' +matchingScores);
                        Map<String, Object> matchingScoresOverall= ((Map<String, Object>)matchingScores.get('overall'));
                        //System.debug('matchingScoresOverall: ' +matchingScoresOverall);
                        String matchingScoresname= (string) ((Map<String, Object>)matchingScoresOverall.get('classification')).get('name');
                        //System.debug('matchingScoresname: ' +matchingScoresname);
                        //call method to extract required fields data
                        if(matchingScoresname != 'No Match') {
                            extractFields(addressesList, namesList, externalIdStr, matchingScoresname);
                        }    
                    }
                }
            }
            
            else {
                // Error handling
                System.debug('Error: ' + response.getStatusCode() + ' ' + response.getStatus());
                System.debug('Response Body: ' + response.getBody());
            }
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
        return wrapperList;
    }
    
    public static void extractFields(List<Object> addressesList, List<Object> namesList, string externalId, string matchingScoresname){
        
        try {
            
            AccountDataTableWrapper dw = new AccountDataTableWrapper();
            Map<String, Object> address = (Map<String, Object>) addressesList[0];
            // Extract administrativeAreas
            List<Object> administrativeAreasList = (List<Object>) address.get('administrativeAreas');
            dw.administrativeAreas = (String) ((Map<String, Object>) administrativeAreasList[0]).get('value');
            // Extract country
            Map<String, Object> country = (Map<String, Object>) address.get('country');
            dw.countryValue = (String) country.get('value');
            dw.countryShortName = (String) country.get('shortName');
            // Extract localities
            List<Object> localitiesList = (List<Object>) address.get('localities');
            dw.Locality = (String) ((Map<String, Object>) localitiesList[0]).get('value');
            // Extract postCodes
            List<Object> postCodesList = (List<Object>) address.get('postCodes');
            dw.postCodes = (String) ((Map<String, Object>) postCodesList[0]).get('value');
            //Extract accountname
            Map<String, Object> namesObject = (Map<String, Object>) namesList[0];
            dw.accountname = (String)namesObject.get('value');
            // Extract Externalid
            dw.externalId = externalId;
            // Extract thoroughfaresList
            List<Object> thoroughfaresList = (List<Object>) address.get('thoroughfares');
            //System.debug('thoroughfaresList'+thoroughfaresList);
            // Extract Postal Points   
            List<Object> postalDeliveryPointsList = (List<Object>) address.get('postalDeliveryPoints');
            // System.debug('temp 138' + ((Map<String, Object>) postalDeliveryPointsList[0]).get('value'));
            String tempstr = (String)((Map<String, Object>) postalDeliveryPointsList[0]).get('value');
            List<String> parts = tempstr.split(',');
            Set<String> companyCodes = new Set<String>();
            Set<String> salesArea = new Set<String>();
            
            for(String part : parts) {
                if(part.contains('CompanyCode')) {
                    List<String> codeParts = part.split(':');
                    if(codeParts.size() == 2) {
                        companyCodes.add(codeParts[1].trim());
                    }
                }
                
                if(part.contains('SalesArea')) {
                    // Extract the SalesArea value
                    List<String> areaParts = part.split(':');
                    if(areaParts.size() == 2) {
                        salesArea.add(areaParts[1].trim());
                    }
                }
            }
            //System.debug('CompanyCodes: ' + String.join(companyCodes, ','));
            string finalcompanycodes ;
            string finalsalesArea ;
            if(companyCodes.size() >= 1) {
                finalcompanycodes = String.join(companyCodes, ',');
            }
            if(salesArea.size() >= 1) {
                finalsalesArea = String.join(salesArea, ',');
            }
            dw.salesArea = finalsalesArea;
            dw.companyCodes = finalcompanycodes;
             dw.thoroughfares = (String) ((Map<String, Object>) thoroughfaresList[0]).get('number') +' '+ (String) ((Map<String, Object>) thoroughfaresList[0]).get('value');
            // Extract matchingScoresname
            dw.matchingScoreString = matchingScoresname;
            //System.debug(dw.matchingScoreString+'dw.matchingScoreString');
            wrapperList.add(dw);
            //System.debug(' wrapperList: ' + wrapperList );
            
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<AccountDataTableWrapper> generateRequestBody(String recordIdStr){
        List<AccountDataTableWrapper>responseFields=new List<AccountDataTableWrapper>();
        accRecordId=recordIdStr;
        try {
            Account acc = [SELECT Id,Name, ShippingStreet,ShippingCity,ShippingState,ShippingPostalCode,ShippingCountryCode FROM Account Where id =:accRecordId  LIMIT 1];
            //system.debug('acc'+acc);
            
            jsonInput = '{\n' +
                ' "accountName" : "'+acc.Name+'",\n'+
                ' "shippingStreet" : "'+acc.ShippingStreet+'",\n'+
                ' "shippingCity" : "'+acc.ShippingCity+'",\n'+
                ' "shippingState" : "'+acc.ShippingState+'",\n'+
                ' "shippingZipcode" : "'+acc.ShippingPostalCode+'",\n'+
                ' "shippingCountry" : "'+acc.ShippingCountryCode+'"\n}';
            responseFields = calloutApi();
            //System.debug('responseFields'+responseFields);
        }
        catch(Exception e){
            System.debug('Exception'+ e);
            throw new AuraHandledException(e.getMessage());
       }
        return responseFields;
    }
    
    private class AccountDataTableWrapper {
        @AuraEnabled
        public String accountname {get;set;}
        @AuraEnabled
        public String countryShortName {get;set;}
        @AuraEnabled
        public String countryValue {get;set;}
        @AuraEnabled
        public String administrativeAreas {get;set;}
        @AuraEnabled
        public String postCodes {get;set;}
        @AuraEnabled
        public String  externalId {get;set;}
        @AuraEnabled
        public String  Locality {get;set;}
        @AuraEnabled
        public String  thoroughfares {get;set;}
        @AuraEnabled
        public String  matchingScoreString {get;set;}
        @AuraEnabled
        public String  salesArea {get;set;}
        @AuraEnabled
        public String  companyCodes {get;set;}
    }
}