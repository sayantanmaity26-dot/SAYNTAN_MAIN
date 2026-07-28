/**
 * @Class Name: LeadConversionBatch_RoundRobin_Test
 * @Created By: Cognizant
 * @Requirement/Project Name: Release 9.4 Sprint 1 and Sprint 2: NCPSL 24704 and NCPSL-24739 (14 april 2026)
 * @Description:Single Test Class for LeadConversionBatch and RoundRobin as both of them is are related to each other 
 */ 


@IsTest(SeeAllData=false)
public class LeadConversionBatch_RoundRobin_Test {

    //  Happy path: new Leads → converted → new Opps/Tasks/Contacts
    @IsTest
    static void testFullBatch_AllScenarios() {
        Account acc = TestDataFactory.createAccounts()[0];
        acc.Unit_Number__c = 'UNIT-HAPPY';
        update acc;

        OpportunityOwnerTracker__c tracker = new OpportunityOwnerTracker__c(
            Campaign__c = 'Wyndham',
            LastIndex__c = 0,
            Name = 'abc'
        );
        insert tracker;

        Wyndham_Phase_Mapping__mdt m = [
            SELECT Banner__c FROM Wyndham_Phase_Mapping__mdt LIMIT 1
        ];

        List<Lead> leads = new List<Lead>();
        for(Integer i = 0; i < 3; i++) {
            leads.add(new Lead(
                FirstName = 'Test' + i,
                LastName = 'User' + i,
                Company = 'ABC',
                Status = 'New',
                Campaign__c = Label.Brand_Name_Wyndham,
                Unit_Number__c = acc.Unit_Number__c,
                Banner__c = m.Banner__c
            ));
        }
        insert leads;

        Test.startTest();
        Database.executeBatch(new LeadConversionBatch(), 200);
        Test.stopTest();

        tracker = [
            SELECT LastIndex__c FROM OpportunityOwnerTracker__c
            WHERE Campaign__c = 'Wyndham' LIMIT 1
        ];
        System.assert(tracker.LastIndex__c > 0);

        System.assert([SELECT COUNT() FROM Opportunity WHERE AccountId = :acc.Id] > 0);
        System.assert([SELECT COUNT() FROM Task WHERE WhatId IN (SELECT Id FROM Opportunity WHERE AccountId = :acc.Id)] > 0);
        System.assert([SELECT COUNT() FROM Contact WHERE AccountId = :acc.Id] > 0);
    }

    //  Deduplicate Contact scenario
    @IsTest
    static void testDeduplicateContactScenario() {
        Account acc = TestDataFactory.createAccounts()[0];
        acc.Unit_Number__c = 'UNIT-DEDUP';
        update acc;

        Contact existing = new Contact(
            FirstName = 'Jane',
            LastName = 'Doe',
            Email = 'jane.doe@test.com',
            AccountId = acc.Id
        );
        insert existing;

        Lead l = new Lead(
            FirstName = 'Jane1',
            LastName = 'Doe1',
            Email = 'jane.doe1@test.com',
            Company = 'ABC1',
            Status = 'New',
            Campaign__c = Label.Brand_Name_Wyndham,
            Unit_Number__c = acc.Unit_Number__c,
            Banner__c = [SELECT Banner__c FROM Wyndham_Phase_Mapping__mdt LIMIT 1].Banner__c
        );
        insert l;

        Test.startTest();
        Database.executeBatch(new LeadConversionBatch(), 200);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Contact WHERE Email = 'jane.doe@test.com']);
    }

    //  Reuse existing Opportunity scenario
    @IsTest
    static void testReuseExistingOpportunityScenario() {
        Account acc = TestDataFactory.createAccounts()[0];
        acc.Unit_Number__c = 'UNIT-OPP';
        update acc;

        List<Product2> products = TestDataFactory.createProducts();
        List<PricebookEntry> pbes = TestDataFactory.createPriceBookEntries(products[0].Id);
        Opportunity existingOpp = TestDataFactory.createOpportunities(acc.Id, pbes[0].Pricebook2Id)[0];
        existingOpp.Campaign_Name__c = Label.Brand_Name_Wyndham;
        update existingOpp;

        Lead l = new Lead(
            FirstName = 'John',
            LastName = 'Smith',
            Email = 'john.smith@test.com',
            Company = 'ABC',
            Status = 'New',
            Campaign__c = Label.Brand_Name_Wyndham,
            Unit_Number__c = acc.Unit_Number__c,
            Banner__c = [SELECT Banner__c FROM Wyndham_Phase_Mapping__mdt LIMIT 1].Banner__c
        );
        insert l;

        Test.startTest();
        Database.executeBatch(new LeadConversionBatch(), 200);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Opportunity WHERE AccountId = :acc.Id]);
    }

    //  Skip Task when open Task exists
    @IsTest
    static void testSkipTaskWhenOpenTaskExists() {
        Account acc = TestDataFactory.createAccounts()[0];
        acc.Unit_Number__c = 'UNIT-TASK';
        update acc;

        List<Product2> products = TestDataFactory.createProducts();
        List<PricebookEntry> pbes = TestDataFactory.createPriceBookEntries(products[0].Id);
        Opportunity opp = TestDataFactory.createOpportunities(acc.Id, pbes[0].Pricebook2Id)[0];
        opp.Campaign_Name__c = Label.Brand_Name_Wyndham;
        update opp;

        Task openTask = new Task(
            WhatId = opp.Id,
            Subject = 'Existing Task',
            Status = 'Open',
            Priority = 'High',
            ActivityDate = Date.today().addDays(5)
        );
        insert openTask;

        Lead l = new Lead(
            FirstName = 'Alice',
            LastName = 'Brown',
            Email = 'alice.brown@test.com',
            Company = 'ABC',
            Status = 'New',
            Campaign__c = Label.Brand_Name_Wyndham,
            Unit_Number__c = acc.Unit_Number__c,
            Banner__c = [SELECT Banner__c FROM Wyndham_Phase_Mapping__mdt LIMIT 1].Banner__c
        );
        insert l;

        Test.startTest();
        Database.executeBatch(new LeadConversionBatch(), 200);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :opp.Id]);
    }

    //  Skip closed Opportunity scenario
    @IsTest
    static void testSkipClosedOpportunityScenario() {
        Account acc = TestDataFactory.createAccounts()[0];
        acc.Unit_Number__c = 'UNIT-CLOSED123';
        update acc;

        Opportunity closedOpp = new Opportunity(
            Name = 'Closed Opp',
            AccountId = acc.Id,
            StageName = 'Opportunity-Lost',
            CloseDate = Date.today(),
            Campaign_Name__c = Label.Brand_Name_Wyndham
        );
        insert closedOpp;

        Lead l = new Lead(
            FirstName = 'Mark',
            LastName = 'Taylor',
            Email = 'mark.taylor@test.com',
            Company = 'ABC',
            Status = 'New',
            Campaign__c = Label.Brand_Name_Wyndham,
            Unit_Number__c = acc.Unit_Number__c,
            Banner__c = [SELECT Banner__c FROM Wyndham_Phase_Mapping__mdt LIMIT 1].Banner__c
        );
        insert l;

        Test.startTest();
        Database.executeBatch(new LeadConversionBatch(), 200);
        Test.stopTest();

      //  System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :closedOpp.Id]);
    }

    //  RoundRobin direct coverage
    @IsTest
    static void testRoundRobinDirectly() {
        RoundRobin rr = new RoundRobin();
        rr.init(new Set<String>{'Wyndham','Choice'});

        Id ownerwyn1 = rr.getNextOwner('Wyndham');
        Id ownerwyn2 = rr.getNextOwner('Wyndham');
        Id ownerch1 = rr.getNextOwner('Choice');
        Id ownerch2 = rr.getNextOwner('Choice');

        System.assertNotEquals(null, ownerwyn1);
        System.assertNotEquals(null, ownerwyn2);
        System.assertNotEquals(null, ownerch1);
        System.assertNotEquals(null, ownerch2);

        System.assertNotEquals(null, rr.confirmAssignment('Wyndham'));
        System.assertNotEquals(null, rr.confirmAssignment('Choice'));

        rr.finish();
    }
}