global class GenesysPerformanceReport {
    
    public static Map<String,entities> agentMap = new Map<String,entities>();
    public static Map<String,String> agentIdvsName = new Map<String,String>();
    public static Map<String,Genesys_API_Credentials__mdt> genesysApiDetails = new Map<String,Genesys_API_Credentials__mdt>();    
    
    @future(callout=true)
    public static void getPerformanceReport(String interval) {

        DateTime IntervalRetrived = (DateTime)JSON.deserialize('"' + interval.split('/')[0] + '"', DateTime.class);
        try{
            String token = getAuthenticationToken();       
            Map<String,user> newUserMap = new Map<String,user>();
            if(token !=  null){
                Genesys_API_Credentials__mdt reportApi = genesysApiDetails.get('Performance_Report');
                if(reportApi != null && reportApi.Request_Body__c != null) {
                    String authToken = 'Bearer '+token;
                    String body = '{  "interval": "[interval]",  "timezone": "PDT",  "groupBy": ["queueId","userId"],  "metrics": [    "nTransferred",    "nBlindTransferred",    "tAcw",    "tHandle",    "nConsultTransferred",    "nBlindTransferred",    "tAnswered",    "tHeld",    "tTalk" ,"tWait" ],  "filter": {    "type": "and",    "predicates": [      {        "dimension": "mediaType",        "value": "voice"      }    ]  }}';
                    HttpRequest req = new HttpRequest();
                    req.setEndpoint(reportApi.Endpoint__c);
                    req.setMethod('POST');
                    req.setHeader('Host', 'api.mypurecloud.de');
                    req.setHeader('Content-Type', 'application/json');
                    req.setHeader('Authorization', authToken);
                    req.setBody(body.replace('[interval]',interval));
                    Http http = new Http();
                    HTTPResponse res = http.send(req);
                    if(res.getStatusCode() == 200){
                        system.debug(res.getBody());                    
                        Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                        if(!responseBody.isEmpty()){
                            List<Object> result = (List<Object>) responseBody.get('results');                  
                            Map<String,Object> dataMap = new Map<string,Object>();
                            Map<String,Object> queueMap = new Map<string,Object>();
                            for(Object str : result){
                                string json = JSON.serializePretty(str);
                                Map<String,Object> resultMap = (Map<String,Object>) str;
                                Map<String,Object> groupMap =  (Map<String,Object>) resultMap.get('group');                            
                                system.debug(resultMap);
                                system.debug(groupMap);
                                if((String)groupMap.get('userId') != null){
                                    dataMap.put((String)groupMap.get('userId'),resultMap.get('data'));
                                }
                                if((String)groupMap.get('queueId') == System.Label.Genesys_CSA_Queue){
                                    queueMap.put((String)groupMap.get('queueId'),resultMap.get('data'));
                                }
                            }
                            system.debug(queueMap);
                            Map<String,List<dataWrapper>> wrapperList = new Map<String,List<dataWrapper>>();
                            List<String> userList = new List<String>();
                            Map<String,user> userMap = new Map<String,user>();
                            for(user ut : [Select Id,Genesys_Id__c,FederationIdentifier from user where Genesys_Id__c != null]){
                                userMap.put(ut.Genesys_Id__c,ut);
                            }
                            List<dataWrapper> queueDetail;
                            for(String queue : queueMap.keyset()){
                                String queueData = JSON.serializePretty(queueMap.get(queue));
                                String tempReplace = queueData.replace('stats','statvalues');
                                queueDetail = (List<dataWrapper>) JSON.deserialize(tempReplace, List<dataWrapper>.class);
                                if(wrapperList.containsKey(queue)){
                                    List<dataWrapper> queueTemp = wrapperList.get(queue);
                                    queueTemp.add(queueDetail[0]);
                                    wrapperList.put(queue,queueTemp);
                                } else {                    
                                    wrapperList.put(queue,new List<dataWrapper> {queueDetail[0]});
                                }
                            }
                            system.debug('queueDetail'+queueDetail);
                            for(String user : dataMap.keyset()){
                                String temp = JSON.serializePretty(dataMap.get(user));
                                String tempReplace = temp.replace('stats','statvalues');
                                List<dataWrapper> test = (List<dataWrapper>) JSON.deserialize(tempReplace, List<dataWrapper>.class);
                                test[0].userId = user;
                                if(!userMap.containsKey(user)){
                                    userList.add(user);
                                }
                                test[0].userId = user;

                                if(wrapperList.containsKey(user)){
                                    List<dataWrapper> tempP = wrapperList.get(user);
                                    tempP.add(test[0]);
                                    wrapperList.put(user,tempP);
                                } else {                    
                                    wrapperList.put(user,new List<dataWrapper> {test[0]});
                                }
                            }
                            if(userList.size()>0){
                                newUserMap = getNewUsers(userList,authToken);
                            }            
                            List<Genesys_Performance_Logs__c> insertList = new List<Genesys_Performance_Logs__c>(); 

                            Genesys_Performance_Logs__c log;
                            Id agenetrecordtypeId = Schema.getGlobalDescribe().get(NCPConstants.REPORT_OBJECT).getDescribe().getRecordTypeInfosByDeveloperName().get(NCPConstants.AGENT_RECORDTYPE).getRecordTypeId();
                            Id queuerecordtypeId = Schema.getGlobalDescribe().get(NCPConstants.REPORT_OBJECT).getDescribe().getRecordTypeInfosByDeveloperName().get(NCPConstants.QUEUE_RECORDTYPE).getRecordTypeId();
                            for(String usr : wrapperList.keySet()){
                                log = new Genesys_Performance_Logs__c();
                                if(usr == System.Label.Genesys_CSA_Queue){
                                    log.RecordTypeId = queuerecordtypeId;
                                    log.Queue_Name__c = NCPConstants.CSA_GENESYS_QUEUE;
                                    log.Participant_Name__c = log.Queue_Name__c;
                                } else {
                                    log.RecordTypeId = agenetrecordtypeId;
                                    log.Participant_Name__c = agentIdvsName.get(usr);
                                }
                                log.AgentvsDate__c = usr+NCPConstants.HYPHEN+interval;
                                log.Interval__c = (DateTime)JSON.deserialize('"' + interval.split('/')[0] + '"', DateTime.class)+1;
                                
                                if(userMap.containsKey(usr)){
                                    log.Agent_Name__c = userMap.get(usr).Id;
                                } else if (newUserMap.containsKey(usr)){
                                    log.Agent_Name__c = newUserMap.get(usr).Id;
                                }
                                for(Metric m : wrapperList.get(usr)[0].metrics){
                                    if(m.statvalues.sum != null && m.statvalues.count != null){
                                        String value = String.valueOf(Time.newInstance(0, 0, 0,(m.statvalues.sum)/m.statvalues.count)).replace('Z','');                            
                                        system.debug(m.metric+' '+m.statvalues);
                                        if(m.metric == Ncpconstants.THANDLED){
                                            log.Avg_Handle_Time__c = value;
                                            log.Handled_Calls__c = m.statvalues.count;
                                        } else if(m.metric == Ncpconstants.tAnswered){
                                            log.Answered_Calls__c = m.statvalues.count;
                                        } else if(m.metric == Ncpconstants.tTalk){
                                            log.Avg_Talk_Time__c = value;
                                        } else if(m.metric == Ncpconstants.tHeld){
                                            log.Avg_Hold_Time__c = value;
                                            log.Held__c = m.statvalues.count;
                                        } else if(m.metric == Ncpconstants.tAcw){
                                            log.Avg_ACW__c = value;
                                        } else if(m.metric == Ncpconstants.TWAIT){
                                            log.Max_Wait_time__c = String.valueOf(Time.newInstance(0, 0, 0,m.statvalues.max)).replace('Z',''); 
                                        }
                                    }
                                    if(m.metric == Ncpconstants.nTransferred){
                                        log.Transferred__c = m.statvalues.count;
                                    } else if(m.metric == Ncpconstants.nBlindTransferred){
                                        log.Blind_Transfers__c = m.statvalues.count;
                                    } else if(m.metric == Ncpconstants.nConsultTransferred){
                                        log.Consult_Transfers__c = m.statvalues.count;
                                    }                  
                                }
                                insertList.add(log);
                            }
                            if(!insertList.isEmpty()){
                                Upsert insertList AgentvsDate__c;
                            }
                            
                        } else {
                            system.debug(JSON.deserializeUntyped(res.getBody()));
                        }
                    }
                }
            } else {
                system.debug('Unable to get Authentication token');
            }
        } catch(Exception e){            
            HandleCustomException.logException(e, NCPConstants.GENESYS,NCPConstants.AGENT_RECORDTYPE,String.valueOf(IntervalRetrived));
        }
    }

    public static string getAuthenticationToken() {
        for(Genesys_API_Credentials__mdt gy : Genesys_API_Credentials__mdt.getAll().values()){
            genesysApiDetails.put(gy.DeveloperName,gy);
        }
        Genesys_API_Credentials__mdt authApi = genesysApiDetails.get('Authentication_API');                
        if(authApi != null && authApi.Authentication__c && authApi.client_Id__c != null && authApi.client_secret__c != null){
            HttpRequest req = new HttpRequest();
            req.setEndpoint(authApi.endpoint__c);
            req.setMethod('POST');
            String username = authApi.client_Id__c;
            String password = authApi.client_secret__c;
            Blob headerValue = Blob.valueOf(username + ':' + password);
            String authorizationHeader = 'Basic ' +
                EncodingUtil.base64Encode(headerValue);
            req.setHeader('Host', 'api.mypurecloud.de');
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            req.setHeader('Authorization', authorizationHeader);
            String body = authApi.request_body__c;
            req.setBody(body);
            Http http = new Http();
            HttPResponse res = http.send(req);
            if(res.getStatusCode() == 200){
                Map<String, Object> accessToken = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                system.debug(accessToken.get('access_token'));
                return (String) accessToken.get('access_token');
            } else {
                system.debug(JSON.deserializeUntyped(res.getBody()));
            }
        }
        return null;
    }
    
    public static Map<String,user> getNewUsers(List<String> agentIDList,String test){
        if(test !=  null){
            Genesys_API_Credentials__mdt userApi = genesysApiDetails.get('Genesys_User_Api');
            if(userApi != null && userApi.Endpoint__c != null){
                String userId = string.join(agentIDList,',');
                HttpRequest req2 = new HttpRequest();
                req2.setEndpoint(userApi.Endpoint__c+userId);
                req2.setMethod('GET');
                req2.setHeader('Host', 'api.mypurecloud.de');
                req2.setHeader('Content-Type', 'application/json');
                req2.setHeader('Authorization', test);
                Http http = new Http();
                HTTPResponse res2 = http.send(req2);
                if(res2.getStatusCode() == 200){
                    system.debug(res2.getBody());
                    String replaceResponse = res2.getBody().replace('{"entities":[','');
                    Map<String,Object> agentData = (Map<String,Object>) JSON.deserializeUntyped(res2.getBody());
                    List<entities> testEntity = (List<entities>) JSON.deserialize(JSON.serializePretty(agentData.get('entities')),List<entities>.class);
                    for(entities enty : testEntity){
                        agentMap.put(enty.email.toUpperCase(),enty);
                        agentIdvsName.put(enty.id,enty.name);
                    }            
                } else {
                    system.debug(res2.getStatusCode());
                    system.debug(res2.getBody());            
                }
            }
        }
        return updateUser(agentMap);
    }

    public static HTTPResponse getQueueDetails(){
        String token = getAuthenticationToken();
        HTTPResponse res2;
        if(token !=  null){
            String authToken2 = 'Bearer '+token;
            Genesys_API_Credentials__mdt queueApi = genesysApiDetails.get('Genesys_Queue_Api'); 
            HttpRequest req2 = new HttpRequest();
            req2.setEndpoint(queueApi.endpoint__c);
            req2.setMethod('GET');
            req2.setHeader('Host', 'api.mypurecloud.de');
            req2.setHeader('Content-Type', 'application/json');
            req2.setHeader('Authorization', authToken2);
            Http http = new Http();
            res2 = http.send(req2);            
            if(res2.getStatusCode() == 200){
                system.debug(res2.getBody());               
            } else {
                system.debug(res2.getStatusCode());
                system.debug(res2.getBody());                
            }
        }        
        return res2;
    }
    
    public static Map<String,User> updateUser(Map<String,entities> agentDetails){
        Map<String,User> userUpdateMap = new Map<String,User> ();
        for(User usr : [Select id,genesys_Id__c,FederationIdentifier from user where FederationIdentifier in :agentDetails.keySet()]){           
            usr.genesys_Id__c = agentDetails.get(usr.FederationIdentifier.toUpperCase()).id;
            userUpdateMap.put(usr.genesys_Id__c,usr);
        }
        if(!userUpdateMap.isEmpty()){
            update userUpdateMap.values();
        }
        return userUpdateMap;
    }
    
    public class dataWrapper {
        public string interval;
        public List<Metric> metrics;
        public string userId;
    }
    
    public class Metric {
        public string metric;
        public statvalus statvalues;        
    }
    
    public class statvalus {
        public integer min;
        public integer max;
        public integer sum;
        public integer count;
    }
    
    public class entities {
        public string id;
        public String name;
        public String email;
    }
}