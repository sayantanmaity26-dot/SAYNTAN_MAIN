public class PSS_JunctionRec_Fetch {
    
    @InvocableMethod(label='Fetch Junction Ids')
    public static List<FlowOutputs> fetchAccount(List<List<PSSOrderJunctionObject__c>> inputs){
        
        System.debug('inputs:: '+inputs);
        List<FlowOutputs> junRecs = new List<FlowOutputs>();
        FlowOutputs outputs = new FlowOutputs();
        List<Id> junctionIds = new List<Id>();
        for(List<PSSOrderJunctionObject__c> juncList1: inputs){
            for(PSSOrderJunctionObject__c junId: juncList1){
                junctionIds.add(junId.Id);
            }
        }
        System.debug('junctionIds:: '+junctionIds);
        outputs.junctIds = junctionIds;
        System.debug('outputs.junctIds:: '+outputs.junctIds);
        junRecs.add(outputs);
        System.debug('junRecs:: '+junRecs);
        return junRecs;
    } 
    
    public class FlowOutputs {
        @InvocableVariable
        public List<Id> junctIds;
    }
}