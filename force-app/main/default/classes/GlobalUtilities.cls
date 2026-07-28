/**
* Class Name: GlobalUtilities
* Created By:Arpitha J H 
* Created On: 9/11/2019
* Requirement/Project Name:Sprint 1: NCPSL-232 
* Description:This Global utility class is used to provide Any Bypass usersfor Triggers.
*/
public class GlobalUtilities {
    public static boolean isUserName=false;
    public static boolean triggerBypassUser(string TriggerName) {
        List<ApexTrigger> ApTrig =[SELECT Name,Status FROM ApexTrigger where Name=:TriggerName ];         
        for(ApexTrigger tri:ApTrig){
            String Name= userInfo.getName();
            if(Name!='Automated Process'){
                Id profileId=userinfo.getProfileId();           
                if(profileId!=null){
                    String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
                    String searchText='%'+profileName+'%';
                    List<Bypass_Trigger__mdt> mdtBypass =[Select Id,Bypass_Profile__c from Bypass_Trigger__mdt where Label=:TriggerName and Bypass_Profile__c LIKE:searchText Limit 1];
                    if(!mdtBypass.isEmpty())
                    {
                        isUserName=true;  
                    }
                }
            }
        }
        return isUserName;     
    }
    public class FlowBypassResult {
        @InvocableVariable
        public Boolean isBypassed;
    }
    public static boolean isName = false;
    
    @InvocableMethod(label='Checking flow to bypass or not')
    public static List<FlowBypassResult> flowBypassUser(List<String> FlowName) {
        Set<FlowDefinitionView> flowset = new Set<FlowDefinitionView>();
        
            system.debug('FlowName--'+FlowName);
        List<FlowDefinitionView> flow1 = [SELECT Label FROM FlowDefinitionView WHERE Label IN :FlowName];
        //flowset.addAll(flow1);
        System.debug(flow1);
        FlowBypassResult result = new FlowBypassResult();
        for (FlowDefinitionView f : flow1) {
            
            String Name = UserInfo.getName();
            if (Name != 'Automated Process') {
                Id profileId = UserInfo.getProfileId();
                if (profileId != null) {
                    String profileName = [SELECT Id, Name FROM Profile WHERE Id = :profileId].Name;
                    System.debug(profileName);
                    String searchText = '%' + profileName + '%';
                    List<Bypass_Flow__mdt> mdtBypass = [SELECT Id, Bypass_Profile__c FROM Bypass_Flow__mdt WHERE Flow_Name__c In :FlowName AND Bypass_Profile__c LIKE :searchText];
                    System.debug('mdtBypass'+ mdtBypass);
                    
                    if (!mdtBypass.isEmpty()) {
                        isName = true;
                    }
                    else
                    {
                        isName = false;
                    }
                    
                }
            }
            
            
                result.isBypassed = isName;
        }
                //List<List<FlowBypassResult>> newlist = new List<List<FlowBypassResult>>();
        //system.debug(newlist.add(new List<FlowBypassResult> { result }));
        List<FlowBypassResult> newlist  = new List<FlowBypassResult>();
        for(String s : flowname){
            newlist.add(result);
        }
        system.debug('newlist'+newlist.size());
        system.debug(new List<FlowBypassResult> { result });
        return newlist;
            
            
    }
}