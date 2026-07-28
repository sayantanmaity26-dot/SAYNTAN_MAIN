public class PSSOrder_Account_Mapping {

    @InvocableMethod(label='Account Mapping')
    public static List<List<PSSOrderJunctionObject__c>> fetchAccount(List<FlowInputs> inputs){
      	
        List<List<PSSOrderJunctionObject__c>> collectionVar1 = new List<List<PSSOrderJunctionObject__c>>();
        //FlowOutputs objOutput = new FlowOutputs();
        System.debug('FIRST collectionVar1:: '+collectionVar1);
        FlowInputs objInput = inputs.get( 0 );
        System.debug('objInput: ' +objInput);
        System.debug('objInput.acc:: '+objInput.acc);
        List<PSSOrderJunctionObject__c> juncList = new List<PSSOrderJunctionObject__c>();
        //Account accLists = 
        if(objInput.acc!=NULL){
        for(Account accList: objInput.acc){
            juncList.add(new PSSOrderJunctionObject__c(Account__c=accList.Id,Excluded_Banners__c=objInput.Excluded_Banner,
                                                      Excluded_FSMs__c=objInput.Excluded_FSM,Excluded_Segments__c=objInput.Excluded_Segment,
                                                      Kit__c=objInput.KitId,Portion_Pack_Size__c=objInput.portionSize,
                                                      ProgramType__c=objInput.ProgType,Promo_Season__c=objInput.PromoSeason,
                                                      Shipping_Charge__c=objInput.ShippingCharge,Ship_Date__c=objInput.ShipDate,
                                                      Unique_PO_Identifier__c=objInput.UniquePOIdentifier,Year__c=objInput.year));
            
        }
        insert juncList;
        
        
        	collectionVar1.add(juncList);
        System.debug('collectionVar1:: '+collectionVar1);
        }
        return collectionVar1;

    }
    
    public class FlowInputs {
        
        @InvocableVariable
   		public List<Account> acc;
        
        @InvocableVariable
        public String Excluded_Banner;
        
        @InvocableVariable
        public String Excluded_FSM;
        
        @InvocableVariable
        public String Excluded_Segment;
        
        @InvocableVariable
        public String portionSize;
        
        @InvocableVariable
        public String PromoSeason;
        
        @InvocableVariable
        public String ProgType;
        
        @InvocableVariable
        public String year;
        
        @InvocableVariable
        public Date ShipDate;
        
         @InvocableVariable
        public String ShippingCharge;
        
        @InvocableVariable
        public String UniquePOIdentifier;
        
        @InvocableVariable
        public Id KitId;
        
    }
    
}