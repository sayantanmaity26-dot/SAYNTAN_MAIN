public without sharing class claimDetailsController {
     @AuraEnabled(cacheable=true)
    public static String getClaimsData(String strOrderId) {
        try {
            // Query the Order record
            Order ord = [SELECT Id, SAP_Ext_Id__c FROM Order WHERE Id = :strOrderId LIMIT 1];
            
            
            // Set up the endpoint with the external ID from the Order record
            //String endpoint = 'https://eur-sdr-int-pub.nestle.com/api/dv-exp-sfdc-sys-mse-custser-api/1/claims?orderNumber=' + ord.SAP_Ext_Id__c;
            Claim_Details_Credentials__mdt credentials = [SELECT Id, client_id__c,client_Secret__c,correlation_id__c,Endpoint_URl__c FROM Claim_Details_Credentials__mdt  LIMIT 1];
            String clientId = credentials.client_id__c ;
            String clientSecret = credentials.client_Secret__c;
            //String correlationId = credentials.correlation_id__c;
            String endpoint = credentials.Endpoint_URl__c;
            endpoint=endpoint+ord.SAP_Ext_Id__c;
            // Initialize the HTTP request
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setMethod('GET');
            request.setEndpoint(endpoint);
            request.setHeader('client_id', clientId);
            request.setHeader('client_secret', clientSecret);
            request.setTimeout(120000);
            //request.setHeader('x-correlation-id', correlationId);
            
            // Send the HTTP request and get the response
            HttpResponse response = http.send(request);
             System.debug('response'+response.getStatusCode());
            // Check the response status
            if (response.getStatusCode() == 200) {
                // Return the response body if the request was successful
                return response.getBody();
               
            } else {
                // Handle the error response
                return 'Error: ' + response.getStatusCode() + ' ' + response.getStatus();
            }
        } catch (Exception e) {
            // Handle any exceptions that occur during the process
            return 'Exception: ' + e.getMessage();
        }
    }

}