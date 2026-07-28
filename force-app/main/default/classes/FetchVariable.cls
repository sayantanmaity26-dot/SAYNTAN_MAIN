public class FetchVariable {
    
    //@AuraEnabled @InvocableVariable public String language;
    
    @AuraEnabled @InvocableVariable public String ShipmentType;
    @AuraEnabled @InvocableVariable public String PromoSeason;
    @AuraEnabled @InvocableVariable public String Year;
    @AuraEnabled @InvocableVariable
    public String PoIdentifier;
    @AuraEnabled @InvocableVariable
    public String shipDate;
    @AuraEnabled @InvocableVariable
    public String shippingCharge;
    @AuraEnabled @InvocableVariable
    public String ProgramType;
    @AuraEnabled @InvocableVariable
    public String PackSize;
    @AuraEnabled @InvocableVariable
    public String ExcludedSegments;
    @AuraEnabled @InvocableVariable
    public String ExcludedSegmentsLabelName;
    @AuraEnabled @InvocableVariable
    public String ExcludedBanner;
    @AuraEnabled @InvocableVariable
    public String ExcludedBannerLabelName;
    @AuraEnabled @InvocableVariable
    public String ExcludedFSM;
    @AuraEnabled @InvocableVariable
    public String ExcludedFSMLabelName;
    @AuraEnabled @InvocableVariable
    public String KitDetails;
    @AuraEnabled @InvocableVariable
    public List<NCP_Basket_Product__c> KitDetailswithQuantity;  
   
    //*** NCPSL-18553 starts********
    @AuraEnabled @InvocableVariable
    public String OrderDescription;
    //*** NCPSL-18553 starts********
    @InvocableMethod(label='PSS Preview Data')
    
    public static List<String> filterAcc1(List<List<FetchVariable>> inputs){
		
        String JSONString = JSON.serialize(inputs);
        System.debug('JSONString:: '+JSONString);        
        List<String> JsonList = new List<String>();
        JSONList.add(JSONString);
        
        return JSONList;

    }
    
 
}