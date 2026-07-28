@isTest
public class DeleteProductsApexTest {

    @testSetup 
    static void createData(){

        Id standardPb = Test.getStandardPricebookId();

        List<RecordType> recType1=[
            Select Id,Name, DeveloperName 
            from RecordType 
            where DeveloperName='Quote_Trade_Asset'
        ];

        if(recType1.isEmpty()){
            recType1 = [
                SELECT Id, Name, DeveloperName
                FROM RecordType
                WHERE SObjectType = 'Quote'
                LIMIT 1
            ];
        }

        Pricebook2 pbk1 = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        update pbk1;

        Product2 prod = new Product2(
            Name='test1',
            Family='Liner',
            IsActive=true
        );
        insert prod;        

        List<PricebookEntry> pe1=[
            SELECT Pricebook2Id,
                   UnitPrice,
                   Product2Id,
                   Id,
                   Product2.Name
            FROM PricebookEntry 
            where Pricebook2Id = :standardPb 
            AND Product2Id = :prod.Id 
            AND IsActive = true 
            LIMIT 1
        ];

        if(pe1.isEmpty()){
            PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = standardPb,
                Product2Id  = prod.Id,
                UnitPrice   = 100,
                IsActive    = true
            );
            insert pbe;
            pe1.add(pbe);
        }

        Account acc = new Account(
            Name = 'Test Acc1',
            Segment__c = '0611',
            IndustryCode__c = '061113',
            Account_Type__c='SAP Account',
            Pricebook_TradeAssets__c = standardPb
        );
        insert acc;

        Opportunity opp = new Opportunity(
            AccountId=acc.id,
            Name='test Oppty',
            CloseDate=system.today(),
            StageName = 'Target'
        );
        insert opp;

        Quote qt = new Quote(
            Name='test quote',
            OpportunityId=opp.id,
            Pricebook2Id = standardPb,
            Representative_Account__c=acc.Id,                          
            RecordTypeId= recType1[0].id,
            Status = 'Draft'
        );
        insert qt;

        QuoteLineItem qliliner = new QuoteLineItem(
            QuoteId=qt.id,
            PriceBookEntryID=pe1[0].id,
            Quantity=4,
            UnitPrice=pe1[0].unitprice
        );
        insert qliliner;

        //System.assertEquals(4, qliliner.Quantity);
    }

    @isTest 
    static void fetchQLIRecordTest() {

        List<QuoteLineItem> queLineItemsList=[
            Select Id 
            FROM QuoteLineItem
        ];

        List<String> lstQuoteLineItems = new List<String>();

        if(!queLineItemsList.isEmpty())
        {
            for(QuoteLineItem quoteObj:queLineItemsList)
                lstQuoteLineItems.add(quoteObj.Id);
        }

        //System.assertEquals(1, lstQuoteLineItems.size());

        Test.startTest();
        DeleteProductsApex.deleteMultipleQLIRecord(lstQuoteLineItems);
        Test.stopTest();
    }
}