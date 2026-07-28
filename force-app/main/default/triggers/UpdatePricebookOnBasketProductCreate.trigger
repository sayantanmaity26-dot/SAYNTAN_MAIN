trigger UpdatePricebookOnBasketProductCreate on NCP_Basket_Product__c (after insert) {
    // Get the ID of the NPS List Price pricebook
    Id npsListPricebookId;
    List<Pricebook2> pricebookList = [SELECT Id FROM Pricebook2 WHERE Name = 'NPS List Price' AND IsActive = true LIMIT 1];
    if (!pricebookList.isEmpty()) {
        npsListPricebookId = pricebookList[0].Id;
    } else {
        return; // Exit if the pricebook is not found
    }
    //Added the below line no.12 as a part of NCPSL-23264
    Id standardPricebookId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;	
        
    //Get Representative Accounts and their pricebooks
    List<Account> repAccounts = [
        SELECT Id, Pricebook_FinishedGoods__c, Pricebook_TradeAssets__c
        FROM Account
        WHERE NCP_Representative_Account__c = true
    ];
    // Collect Product2 IDs
    Set<Id> productIds = new Set<Id>();
    for (NCP_Basket_Product__c bp : Trigger.new) {
        if (bp.Basket_Name__c != null) {
            productIds.add(bp.Basket_Name__c);
        }
    }
    
    // Query Product2 records to get Material_Type__c
    Map<Id, Product2> productMap = new Map<Id, Product2>(
        [SELECT Id, Material_Type__c FROM Product2 WHERE Id IN :productIds]
    );

    List<PricebookEntry> pricebookEntriesToInsert = new List<PricebookEntry>();
    
    for (NCP_Basket_Product__c basketProduct : Trigger.new) {
        // Check if the basket product is linked to a Product2 record
        if (basketProduct.Basket_Name__c != null) { // Assuming `Product__c` is the lookup field to `Product2`
            Id productId = basketProduct.Basket_Name__c;

            // Get material type from Product2
            String materialType = productMap.containsKey(productId) ? productMap.get(productId).Material_Type__c : null;
 			// Check if the product is already in the NPS List Price pricebook
            List<PricebookEntry> existingEntries = [
                SELECT Id FROM PricebookEntry
                WHERE Product2Id = :productId AND Pricebook2Id = :npsListPricebookId
            ];
            //Added this as a part of NCPSL-23264
            if (existingEntries.isEmpty()) {
                // Check if product has a standard price
                List<PricebookEntry> standardEntries = [
                    SELECT Id FROM PricebookEntry
                    WHERE Product2Id = :productId AND Pricebook2Id = :standardPricebookId
                ];
                
                
                Boolean standardAlreadyQueued = false;
                Boolean customAlreadyQueued = false;
                
                for (PricebookEntry entry : pricebookEntriesToInsert) {
                    if (entry.Product2Id == productId && entry.Pricebook2Id == standardPricebookId) {
                        standardAlreadyQueued = true;
                    }
                    if (entry.Product2Id == productId && entry.Pricebook2Id == npsListPricebookId) {
                        customAlreadyQueued = true;
                    }
                }
                
                
                if (standardEntries.isEmpty() && !standardAlreadyQueued) {
                    // Insert standard price first
                    pricebookEntriesToInsert.add(new PricebookEntry(
                        Product2Id = basketProduct.Basket_Name__c,
                        Pricebook2Id = standardPricebookId,
                        UnitPrice = 1,
                        IsActive = true
                    ));
                }
                // Now insert into custom pricebook
                if (!customAlreadyQueued) {
                    pricebookEntriesToInsert.add(new PricebookEntry(
                        Product2Id = productId,
                        Pricebook2Id = npsListPricebookId,
                        UnitPrice = 1,
                        IsActive = true
                    ));
                }
            }


            // Add to Representative Account Pricebooks based on Material Type
            for (Account acc : repAccounts) {
                Id repPricebookId;

                if (materialType == 'ZGNV') {
                    repPricebookId = acc.Pricebook_TradeAssets__c;
                } else if (materialType == 'FERT') {
                    repPricebookId = acc.Pricebook_FinishedGoods__c;
                } else {
                    continue;
                }

                if (repPricebookId != null) {
                    List<PricebookEntry> existingRepEntries = [
                        SELECT Id FROM PricebookEntry
                        WHERE Product2Id = :productId AND Pricebook2Id = :repPricebookId
                    ];

                    Boolean alreadyQueued = false;
                    for (PricebookEntry entry : pricebookEntriesToInsert) {
                        if (entry.Product2Id == productId && entry.Pricebook2Id == repPricebookId) {
                            alreadyQueued = true;
                            break;
                        }
                    }

                    if (existingRepEntries.isEmpty() && !alreadyQueued) {
                        pricebookEntriesToInsert.add(new PricebookEntry(
                            Product2Id = productId,
                            Pricebook2Id = repPricebookId,
                            UnitPrice = 1,
                            IsActive = true
                        ));
                    }
                }
            }
            
            //Commented below lines as a part of NCPSL-23264
            /* if (existingEntries.isEmpty()) {
           // Add the product to the NPS List Price pricebook with UnitPrice = 1
                    pricebookEntriesToInsert.add(new PricebookEntry(
					Product2Id = basketProduct.Basket_Name__c,
					Pricebook2Id = npsListPricebookId,
					UnitPrice = 1,
					IsActive = true
					));
			} */
        } else {
        }
    }
    
    // Insert new pricebook entries if any
    if (!pricebookEntriesToInsert.isEmpty()) {
        insert pricebookEntriesToInsert;
    }
}