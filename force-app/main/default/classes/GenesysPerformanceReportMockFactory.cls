public class GenesysPerformanceReportMockFactory implements HttpCalloutMock{
	public HTTPResponse respond(HTTPRequest req) {
        Map<String,Genesys_API_Credentials__mdt> genesysApiDetails = new Map<String,Genesys_API_Credentials__mdt>();
        for(Genesys_API_Credentials__mdt gy : Genesys_API_Credentials__mdt.getAll().values()){
            genesysApiDetails.put(gy.DeveloperName,gy);
        }
        String endpoint = req.getEndpoint();
        system.debug(endpoint);
        HttpResponse res = new HttpResponse();
        if(endpoint == genesysApiDetails.get('Authentication_API').endpoint__c){
            res = authenticationResponse();
        } else if(endpoint == genesysApiDetails.get('Performance_Report').endpoint__c){            
            res = performanceReportResponse();
        } else if(endpoint.contains(genesysApiDetails.get('Genesys_User_Api').endpoint__c)){
            res = newUserAPIResponse();            
        } else {
            res = queueAPIResponse();            
        }
        return res;
    }
    
    public static HTTPResponse authenticationResponse(){
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        res.setBody('{"access_token":"Vn5NsolhkgW79x0XoRVW-3s7scp756YJE9lVllh6ryVURBVEC8okvnt3aaqtwI7DEHexGqkIIz0wmNNT4_gZSg"}');
        res.setStatusCode(200);
        res.setStatus('OK');
        return res;
    }
    
    public static HTTPResponse performanceReportResponse(){
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"results":[{"group":{"mediaType":"voice","queueId":"5427b669-67f6-4aaa-8cbb-645a307740d2","userId":"c748e411-c5ff-4c99-ac9f-221ad9a3fc38"},'+
                    '"data":[{"interval":"2024-05-20T00:00:00.000Z/2024-05-21T00:00:00.000Z","metrics":[{"metric":"tAcw","stats":{"max":2523681,"min":4431,"count":4,"sum":2654849}},'+
                    '{"metric":"tAnswered","stats":{"max":14520,"min":8076,"count":4,"sum":45632}},{"metric":"tHandle","stats":{"max":2648285,"min":243164,"count":4,"sum":3477407}},'+
                    '{"metric":"tTalk","stats":{"max":250517,"min":124604,"count":4,"sum":822558}}]}]},'+
                    '{"group":{"mediaType":"voice","queueId":"5427b669-67f6-4aaa-8cbb-645a307740d2","userId":"d7d15e09-8c23-4e28-9979-6ada7ff05a27"},'+
                    '"data":[{"interval":"2024-05-20T00:00:00.000Z/2024-05-21T00:00:00.000Z","metrics":[{"metric":"tAcw","stats":{"max":164680,"min":83519,"count":2,"sum":248199}},'+
                    '{"metric":"tAnswered","stats":{"max":13045,"min":13045,"count":1,"sum":13045}},{"metric":"tHandle","stats":{"max":213466,"min":94326,"count":2,"sum":307792}},'+
                    '{"metric":"tTalk","stats":{"max":48786,"min":48786,"count":1,"sum":48786}}]}]},{"group":{"mediaType":"voice","queueId":"5427b669-67f6-4aaa-8cbb-645a307740d2"},'+
                    '"data":[{"interval":"2024-05-20T00:00:00.000Z/2024-05-21T00:00:00.000Z","metrics":[{"metric":"tWait","stats":{"max":63079,"min":1477,"count":3,"sum":66192}}]}]}]}');
        res.setStatusCode(200);
        res.setStatus('OK');
        return res;
    }
    
    public static HTTPResponse newUserAPIResponse(){
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"entities":[{"id":"c748e411-c5ff-4c99-ac9f-221ad9a3fc38","name":"Antonio Peraza","division":{"id":"791a6dc3-6a92-440e-a69f-ff4a41a8b8af","name":"CSA_Seattle","selfUri":"/api/v2/authorization/divisions/791a6dc3-6a92-440e-a69f-ff4a41a8b8af"},"chat":{"jabberId":"6509952d8034481a8ddb7757@nestlesa.orgspan.com"},"email":"antonio.peraza@us.nestle.com"}]}');
        res.setStatusCode(200);
        res.setStatus('OK');
        return res;
    }
    
    public static HTTPResponse queueAPIResponse(){
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"entities": [{"id": "5427b669-67f6-4aaa-8cbb-645a307740d2","name": "CSA_Seattle_Q","division": {"id": "c0a38bca-03ad-46e6-b0bb-b0b23e9e0f74","name": "Test_Div","selfUri": "/api/v2/authorization/divisions/c0a38bca-03ad-46e6-b0bb-b0b23e9e0f74"},"description": "Test Queue for Seattle CSA","callingPartyName": "Nestle Coffee Machine Test for Dean","callingPartyNumber": "+13149369165","defaultScripts": {},"suppressInQueueCallRecording": true,"selfUri": "/api/v2/routing/queues/b35b21d4-2c02-4425-a446-1777968580ab"}]}');
        res.setStatusCode(200);        
        res.setStatus('OK');
        return res;
    }
}