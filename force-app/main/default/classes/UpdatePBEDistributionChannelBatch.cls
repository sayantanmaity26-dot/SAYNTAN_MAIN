/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Oct 23, 2025
* Class Name      : UpdatePBEDistributionChannelBatch 
* Summary         : Updates Account_DisChan_Product2_ExtID__c with format:
*                   [SAP ID from Pricebook2] + [FG/TA] + [Product Code] for valid Product Code as part of release 8.8 NCPSL-23783
****************************************************************/
global class UpdatePBEDistributionChannelBatch implements Database.Batchable<SObject>, Schedulable {

    // Start method: returns the records to process in the batch
    global Database.QueryLocator start(Database.BatchableContext BC) {
        //System.debug('Starting batch query with full filters');
        // Read label values for FG and TA pricebook names
        String fgName = Label.FS_USD_USA_List_PriceFG_Name;
        String taName = Label.FS_USD_USA_List_PriceTA_Name;
        List<String> pricebookNames = new List<String>{fgName, taName};

        if (!Test.isRunningTest()) {
            // Use label-based Pricebook2 IDs for filtering
            List<Id> pricebookIds = new List<Id>{
                Label.FS_USD_USA_List_PriceFG,
                Label.FS_USD_USA_List_PriceTA
            };

            return Database.getQueryLocator([
                SELECT Id, Product2Id, Pricebook2Id, Account_DisChan_Product2_ExtID__c,
                       Product2.ProductCode, Product2.Basket__c, Product2.Material_Type__c,
                       Product2.IsActive,
                       Pricebook2.Name, Pricebook2.SAP_Id__c, Pricebook2.IsActive
                FROM PricebookEntry
                WHERE Account_DisChan_Product2_ExtID__c = null
                AND Pricebook2Id IN :pricebookIds
                AND Pricebook2.Name IN :pricebookNames
                AND Pricebook2.IsActive = true
                AND Product2.Basket__c = false
                AND Product2.ProductCode != null
            ]);
        } else {
            // In test context, skip Pricebook2Id filter to allow flexibility
            return Database.getQueryLocator([
                SELECT Id, Product2Id, Pricebook2Id, Account_DisChan_Product2_ExtID__c,
                       Product2.ProductCode, Product2.Basket__c, Product2.Material_Type__c,
                       Product2.IsActive,
                       Pricebook2.Name, Pricebook2.SAP_Id__c, Pricebook2.IsActive
                FROM PricebookEntry
                WHERE Account_DisChan_Product2_ExtID__c = null
                AND Pricebook2.Name IN :pricebookNames
                AND Pricebook2.IsActive = true
                AND Product2.Basket__c = false
                AND Product2.ProductCode != null
            ]);
        }
    }

    // Execute method: processes each batch of records
    global void execute(Database.BatchableContext BC, List<PricebookEntry> scope) {
        List<PricebookEntry> toUpdate = new List<PricebookEntry>();
        Set<String> externalIdSet = new Set<String>();
        Set<String> potentialExternalIds = new Set<String>();

        // Build potential External IDs based on SAP ID + FG/TA + ProductCode
        for (PricebookEntry pbe : scope) {
            if (pbe.Product2 != null && pbe.Pricebook2 != null) {
                String productCode = pbe.Product2.ProductCode;

                // Skip if ProductCode contains 'B' and the product code is not null
                if (String.isNotBlank(productCode) && !productCode.contains('B') &&
                    String.isNotBlank(pbe.Pricebook2.SAP_Id__c)) {

                    String typeCode = '';
                    if (pbe.Pricebook2.Name == Label.FS_USD_USA_List_PriceFG_Name) {
                        typeCode = 'FG';
                    } else if (pbe.Pricebook2.Name == Label.FS_USD_USA_List_PriceTA_Name) {
                        typeCode = 'TA';
                    }

                    if (typeCode != '') {
                        String externalId = pbe.Pricebook2.SAP_Id__c + '+' + typeCode + '+' + productCode;
                        potentialExternalIds.add(externalId);
                    }
                }
            }
        }

        // Query existing External IDs to avoid duplicates
        Set<String> existingExternalIds = new Set<String>();
        if (!potentialExternalIds.isEmpty()) {
            for (PricebookEntry existing : [
                SELECT Account_DisChan_Product2_ExtID__c
                FROM PricebookEntry
                WHERE Account_DisChan_Product2_ExtID__c IN :potentialExternalIds
            ]) {
                existingExternalIds.add(existing.Account_DisChan_Product2_ExtID__c);
            }
        }

        // Update records with new External IDs
        for (PricebookEntry pbe : scope) {
            if (pbe.Product2 != null && pbe.Pricebook2 != null) {
                String productCode = pbe.Product2.ProductCode;

                // Skip if ProductCode contains 'B'
                if (String.isNotBlank(productCode) && !productCode.contains('B') &&
                    String.isNotBlank(pbe.Pricebook2.SAP_Id__c)) {

                    String typeCode = '';
                    if (pbe.Pricebook2.Name == Label.FS_USD_USA_List_PriceFG_Name) {
                        typeCode = 'FG';
                    } else if (pbe.Pricebook2.Name == Label.FS_USD_USA_List_PriceTA_Name) {
                        typeCode = 'TA';
                    }

                    if (typeCode != '') {
                        String externalId = pbe.Pricebook2.SAP_Id__c + '+' + typeCode + '+' + productCode;

                        // Ensure uniqueness and avoid overwriting existing External IDs
                        if (!externalIdSet.contains(externalId) && !existingExternalIds.contains(externalId)) {
                            pbe.Account_DisChan_Product2_ExtID__c = externalId;
                            toUpdate.add(pbe);
                            externalIdSet.add(externalId);
                        }
                    }
                }
            }
        }

        // Perform update
        if (!toUpdate.isEmpty()) {
            Database.update(toUpdate, false);
        }
    }

    // Finish method: called after all batches are processed
    global void finish(Database.BatchableContext BC) {
        //System.debug('Batch job finished');
    }

    // Schedulable method: allows scheduling via cron
    global void execute(SchedulableContext sc) {
        UpdatePBEDistributionChannelBatch batchJob = new UpdatePBEDistributionChannelBatch();
        Database.executeBatch(batchJob, 200); // Standard batch size
    }

}