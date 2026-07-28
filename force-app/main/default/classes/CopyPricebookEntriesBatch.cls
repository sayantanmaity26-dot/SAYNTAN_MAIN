public class CopyPricebookEntriesBatch implements Database.Batchable<SObject>, Schedulable {
    
    private String sourcePricebookFGId;
    private String sourcePricebookTAId;
    private String targetPricebookId;
    
    // Constructor to initialize pricebook IDs (this will be used for manual execution and not static values)
    public CopyPricebookEntriesBatch() {
        // Fetch configuration from Custom Metadata (ensure that your metadata type is set correctly)
        BatchConfigurations__mdt batchConfig = [SELECT Source_Pricebook_FG_Id__c, Source_Pricebook_TA_Id__c, Target_Pricebook_Id__c FROM BatchConfigurations__mdt WHERE MasterLabel = 'CopyPricebookConfig' LIMIT 1];
        
        // Initialize pricebook IDs from custom metadata
        this.sourcePricebookFGId = batchConfig.Source_Pricebook_FG_Id__c;
        this.sourcePricebookTAId = batchConfig.Source_Pricebook_TA_Id__c;
        this.targetPricebookId = batchConfig.Target_Pricebook_Id__c;
        
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {        
        
        Set<String> sourcePricebookIds = new Set<String>{sourcePricebookFGId, sourcePricebookTAId};
            
            // Added Pricebook2Id, Base_Price__c, Percent__c, Sales_UnitOfMeasure__c as part of Incident-INC18557090 and also removed IsActive = TRUE
            String query = 'SELECT Product2Id, UnitPrice, IsActive, Pricebook2Id, Base_Price__c, Percent__c, Sales_UnitOfMeasure__c, Product2.Name, Product2.ProductCode ' +
            'FROM PricebookEntry ' +
            'WHERE Pricebook2Id IN :sourcePricebookIds';
        //Commented as a part of Incident-INC18557090
        /**String query = 'SELECT Product2Id, UnitPrice, IsActive,Pricebook2Id, Base_Price__c, Percent__c, Sales_UnitOfMeasure__c, Product2.Name, Product2.ProductCode ' +
'FROM PricebookEntry ' +
'WHERE Pricebook2Id IN :sourcePricebookIds ' +
'AND IsActive = TRUE';**/
        
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<PricebookEntry> sourceEntries) {
        if (sourceEntries.isEmpty()) {
            return;
        }
        // Commented below 2 lines as part of Incident-INC18557090
        // Set<Id> existingProductIds = new Set<Id>();
        //  Map<String, Decimal> existingProducts = new Map<String, Decimal>(); // Map to track product name, code, and price
        //Added as a part of Incident-INC18557090
        Map<String, PricebookEntry> existingProducts = new Map<String, PricebookEntry>();
        for (PricebookEntry npEntry : [SELECT Product2Id, UnitPrice, IsActive, Pricebook2Id, Base_Price__c, Percent__c, Sales_UnitOfMeasure__c 
                                       FROM PricebookEntry 
                                       WHERE Pricebook2Id = :targetPricebookId]) {
                                           String key = npEntry.Product2Id + '-' + npEntry.Pricebook2Id;
                                           existingProducts.put(key, npEntry);
                                       }
        // Commented as part of Incident-INC18557090
        /**   List<PricebookEntry> targetEntries = [
SELECT Product2Id, UnitPrice,Pricebook2Id, Base_Price__c, IsActive, Percent__c, Sales_UnitOfMeasure__c, Product2.Name, Product2.ProductCode 
FROM PricebookEntry 
WHERE Pricebook2Id = :targetPricebookId 
AND IsActive = TRUE
];**/
        
        // Commented this loop as a part of Incident-INC18557090
        /**  for (PricebookEntry npEntry : targetEntries) {
String key = npEntry.Product2.Name + '-' + npEntry.Product2.ProductCode + '-' + npEntry.UnitPrice; // Unique key by name, code, and price
existingProducts.put(key, npEntry.UnitPrice);
existingProductIds.add(npEntry.Product2Id);
} **/
        
        
        List<PricebookEntry> newEntries = new List<PricebookEntry>();
        //Added as a part of Incident-INC18557090       
        List<PricebookEntry> updatedEntries = new List<PricebookEntry>();
        for (PricebookEntry sourceEntry : sourceEntries) {
            //Added as a part of Incident-INC18557090   
            String key = sourceEntry.Product2Id + '-' + targetPricebookId; // Unique key by Product2Id and target Pricebook2Id
            //Commented as a part of Incident-INC18557090 
            // String key = sourceEntry.Product2.Name + '-' + sourceEntry.Product2.ProductCode + '-' + sourceEntry.UnitPrice; // Unique key by name, code, and price
            
            // Added Base_Price__c,Percent__c,Sales_UnitOfMeasure__c as a part of Incident-INC18557090
            if (!existingProducts.containsKey(key)) {
                newEntries.add(new PricebookEntry(
                    Pricebook2Id = targetPricebookId,
                    Product2Id = sourceEntry.Product2Id,
                    UnitPrice = sourceEntry.UnitPrice,
                    IsActive = sourceEntry.IsActive,
                    Base_Price__c = sourceEntry.Base_Price__c,
                    Percent__c = sourceEntry.Percent__c,
                    Sales_UnitOfMeasure__c = sourceEntry.Sales_UnitOfMeasure__c
                ));
                //Commented as a part of Incident-INC18557090
                // existingProducts.put(key, sourceEntry.UnitPrice);
            } else {
                //Added as a part of Incident-INC18557090
                
                PricebookEntry existingEntry = existingProducts.get(key);
                existingEntry.UnitPrice = sourceEntry.UnitPrice;
                existingEntry.IsActive = sourceEntry.IsActive;
                existingEntry.Base_Price__c = sourceEntry.Base_Price__c;
                existingEntry.Percent__c = sourceEntry.Percent__c;
                existingEntry.Sales_UnitOfMeasure__c = sourceEntry.Sales_UnitOfMeasure__c;
                updatedEntries.add(existingEntry);
            }
        }
        
        
        
        if (!newEntries.isEmpty()) {
            try {
                insert newEntries;
            } catch (DmlException e) {            }
        } //Added as a part of Incident-INC18557090
        // Update existing entries
        if (!updatedEntries.isEmpty()) {
            try {
                update updatedEntries;
            } catch (DmlException e) {
            }
        }
    }
    
    // Commented as a part of Incident-INC18557090
    /** else {
System.debug('No new or updated PricebookEntries to insert.');
}
}**/
    
    public void finish(Database.BatchableContext bc) {
    }
    
    // Schedulable method to run the batch process
    public void execute(SchedulableContext sc) {
        CopyPricebookEntriesBatch batchJob = new CopyPricebookEntriesBatch();
        Integer batchSize = 200;  // Standard batch size
        Database.executeBatch(batchJob, batchSize);
    }
    
    // Method to schedule the batch to run every hour
    public static void scheduleBatchEveryHour() {
        String cronExpression = '0 0 0 * * ?'; // This will run the job every hour 0 0 * * ?
        String jobName = 'CopyPricebookEntriesBatchJob';
        
        // Schedule the batch job to run every hour
        System.schedule(jobName, cronExpression, new CopyPricebookEntriesBatch());
    }
}