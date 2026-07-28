/**
* Class Name: OppLineItemHandler
* Created By:Cognizant
* Requirement/Project Name:Release 2, NCPSL-21494
* Description:This Handler will further calls Apex Service Class(OppLineItemServices) where method(createBasketProducts) will be defined to fetch all the details required
*/
public class OppLineItemHandler {
    public static void triggerHandler(List<OpportunityLineItem> oppList) {
        List<OpportunityLineItem> oppLineItemList = new List<OpportunityLineItem>();
        Set<Id> oppIds = new Set<Id>();
        
        for(opportunitylineitem oppline : oppList){
            oppIds.add(oppline.opportunityId);
        }
      
        String oppRecordTypeID = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(system.label.Opportunity_NP_Record_Type).getRecordTypeId();
        Map<Id, Opportunity> opps = new Map<Id, Opportunity>([SELECT ID,recordtypeid, 
                                                          (SELECT ID 
                                                           FROM OpportunityLineItems) 
                                                          FROM Opportunity 
                                                          WHERE ID IN :oppIds]);
        
        // Call method to add basket product if related opportunity has record type 'NP Standard Opportunity'
        for(OpportunityLineItem opp : oppList){
            
            if(opps.get(opp.opportunityId).recordtypeId == oppRecordTypeID){
                oppLineItemList.add(opp);
            }
        }
        // Calling service class to add basket product
        OppLineItemServices.createBasketProducts(oppLineItemList);}
    
}