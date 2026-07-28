/*
@Author:-Khaleelur Rahman
@Date Created :- 27th May,2020
@Description :- Class for methods being called from QuoteTriggerHandler class.  
Modified : The quote created By user and user above thier role haeirchy could delete the quote.
*/
public class QuoteServices { 
    public static void deleteDraftQuote(List<Quote> quoteTriggerObj) 
    {        
            Profile pf= [Select Id from profile where Name='System Administrator'];      
            Id roleId = [select UserRoleId from User where Id =:userinfo.getUserId()].UserRoleId;
            // get all of the roles underneath the user
            Set<Id> allSubRoleIds = getAllSubRoleIds(new Set<ID>{roleId});
            // get all of the ids for the users in those roles
            Map<Id,User> users = new Map<Id, User>([Select Id, Name From User where 
                                                    UserRoleId IN :allSubRoleIds]);
            for(Quote qObj:quoteTriggerObj){
                // No need to  check if user profile is not equal to ISAR and NCP Sales as permission given in profiles
                if(!('Draft'.equalsIgnoreCase(qObj.Status))) {
                    qObj.addError(system.label.DELETE_QUOTE_ERROR);
                }else if(qobj.CreatedById!=UserInfo.getUserId() && UserInfo.getProfileId()!=pf.Id &&!users.containsKey(qobj.CreatedById)) {                    
                    qObj.addError(System.label.DELETE_ERROR_MESSAGE);
                }
                
            }                  
    }
    
    Private static Set<ID> getAllSubRoleIds(Set<ID> roleIds) {   
        Set<ID> currentRoleIds = new Set<ID>();    
        // get all of the roles underneath the passed roles
        for(UserRole userRole :[select Id from UserRole where ParentRoleId 
                                IN :roleIds AND ParentRoleID != null])
            currentRoleIds.add(userRole.Id);  
        if(currentRoleIds.size() > 0)
            currentRoleIds.addAll(getAllSubRoleIds(currentRoleIds));
        return currentRoleIds;
        
    }
    Public static void createTAChecklist(List<Quote>quoteNew,Map<Id,Quote> quoteMapOld){
        List<Quote> quoteLst = new List<Quote>();
        Set<Id> quoteIds = new Set<Id>();
        for(Quote Itr : quoteNew){
            if(Itr.status == 'Accepted' && Itr.status != quoteMapOld.get(Itr.Id).Status  && Itr.Quote_Type__c == 'Trade Assets Quote' && Itr.Synced_with_Portal__c && Itr.Site_Readiness_Active__c){
            quoteLst.add(Itr);
            quoteIds.add(Itr.Id);          
            }
        }
        if(!quoteLst.IsEmpty() && !quoteIds.IsEmpty()){
            QuoteServices.checkTACheckList(quoteLst,quoteIds);
        }
    }
    Public Static Void checkTACheckList(List<Quote> quoteLst, Set<Id>quoteIds){
        List<QuoteLineItem> quoteLineItemsLst = [SELECT Product2Id, SKU__c,Quantity,QuoteId,Product2.Checklist_PowerForm_URL__c,Quote.OpportunityId from QuoteLineItem where QuoteId =:quoteIds];
        List<TA_Checklist__c> taChecklistLst = new List<TA_Checklist__c>();
        try{
        for(QuoteLineItem qlt : quoteLineItemsLst){
            if(!String.isBlank(qlt.Product2.Checklist_PowerForm_URL__c)){
                Integer checklistQty = Integer.ValueOf(qlt.Quantity);
                for(Integer i=-0;i<checklistQty;i++){
                TA_Checklist__c taObj = new TA_Checklist__c();
                taObj.Product__c = qlt.Product2Id;
                taObj.Quote__c = qlt.QuoteId;
                taObj.Opportunity__c = qlt.Quote.OpportunityId;
                //taObj.Recipient_Email__c = qlt.Quote.Opportunity.Recipient_Email__c;
                //taObj.Recipient_Name__c = qlt.Quote.Opportunity.Recipient_Name__c;
                taChecklistLst.add(taObj);
                }
            }
        }
        if(!taChecklistLst.IsEmpty()){
         Insert taChecklistLst;
        }
        }catch(Exception e)
        {
            system.debug('There is an error in QuoteClass class'+ e);
        } 
    }
}