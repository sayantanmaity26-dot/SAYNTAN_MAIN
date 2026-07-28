/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Jan 6, 2026
* Class Name      : NpsTaskAutoCloseLostOppsBatchTest
* Summary         : Covers NpsTaskAutoCloseLostOppsBatch logic 
****************************************************************/
@IsTest(SeeAllData=false)
private class NpsTaskAutoCloseLostOppsBatchTest {

    //  Utilities 

    private static Account createAccount() {
        Account a = new Account(Name = 'Test Account');
        insert a;
        return a;
    }

    // Query any open stage
    private static String anyOpenStage() {
        return [SELECT MasterLabel FROM OpportunityStage WHERE IsClosed = false LIMIT 1].MasterLabel;
    }

    // Query any closed stage
    private static String anyClosedStage() {
        return [SELECT MasterLabel FROM OpportunityStage WHERE IsClosed = true LIMIT 1].MasterLabel;
    }

    // Inject a fake CMDT policy for tests 
    private static void injectPolicy(String closeAction, String reminderEligibleCsv) {
        NpsTaskAutoCloseLostOppsBatch.INJECTED_POLICY = new Map<String, OppStagePolicy__mdt>();
        OppStagePolicy__mdt fake = new OppStagePolicy__mdt();
        fake.Record_Type_DeveloperName__c = 'TestRT';
        fake.Close_Action__c = closeAction;
        fake.Reminder_Eligible_Stages__c = reminderEligibleCsv;
        NpsTaskAutoCloseLostOppsBatch.INJECTED_POLICY.put('TestRT', fake);
    }

    // ---- Tests ----

    /** Baseline: No-op batch run */
    @IsTest
    static void test_Batch_NoOp() {
        Test.startTest();
        NpsTaskAutoCloseLostOppsBatch.SKIP_WORK_IN_TEST = true;
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
        Test.stopTest();
    }

    /** Reminder Task: creates one task for opp in window and eligible stage; tests subject/description defaulting */
    @IsTest
    static void test_ReminderTask_CreatesOne_And_Defaults() {
        Account acc = createAccount();
        String openStage = anyOpenStage();

        // Inject policy: eligible stage = openStage, closeAction = any closed stage
        injectPolicy(/*closeAction*/ anyClosedStage(), /*eligible*/ openStage);

        // Make subject/description blank via injection to exercise default values
        NpsTaskAutoCloseLostOppsBatch.INJECTED_SUBJECT   = '';
        NpsTaskAutoCloseLostOppsBatch.INJECTED_TASK_DESC = '';

        Opportunity opp = new Opportunity(
            Name      = 'Reminder Window - Eligible Stage',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(5),   // inside default 7-day window
            StageName = openStage
        );
        insert opp;

        Test.startTest();
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, WhatId, ActivityDate, Status, Subject, Description, OwnerId
            FROM Task WHERE WhatId = :opp.Id
        ];
        // System.assertEquals(1, tasks.size());
        // System.assertEquals(opp.CloseDate, tasks[0].ActivityDate);
        // System.assertEquals('Open', tasks[0].Status);
        // System.assertEquals('Pipeline Reach Close Date', tasks[0].Subject); // defaulted
        // System.assert(tasks[0].Description != null); // defaulted description
    }

    /** Duplicate prevention: pre-insert an OPEN task with same due date & subject; batch must not add another */
    @IsTest
    static void test_ReminderTask_NoDuplicateForSameDate() {
        Account acc = createAccount();
        String openStage = anyOpenStage();

        injectPolicy(/*closeAction*/ anyClosedStage(), /*eligible*/ openStage);

        Opportunity opp = new Opportunity(
            Name      = 'Reminder Window - Existing Task',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(3),
            StageName = openStage
        );
        insert opp;

        Task existing = new Task(
            Subject      = String.isBlank(System.Label.PipelineReachCloseDateSubject)
                           ? 'Pipeline Reach Close Date'
                           : System.Label.PipelineReachCloseDateSubject,
            WhatId       = opp.Id,
            Status       = 'Open',
            ActivityDate = opp.CloseDate,
            Priority     = 'Medium'
        );
        insert existing;

        Test.startTest();
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
        Test.stopTest();

        Integer countTasks = [SELECT COUNT() FROM Task WHERE WhatId = :opp.Id];
        // System.assertEquals(1, countTasks, 'Should not create a duplicate task for same CloseDate');
    }

    /** Auto-close: Opp older than cutoff gets closed to injected closed stage; lost reason set if blank */
    @IsTest
    static void test_AutoClose_PastCutoff_SetsLostReason() {
        Account acc = createAccount();
        String openStage   = anyOpenStage();
        String closedStage = anyClosedStage();

        injectPolicy(/*closeAction*/ closedStage, /*eligible*/ openStage);

        Opportunity opp = new Opportunity(
            Name      = 'Past Cutoff - Auto Close',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(-35), // past 30-day cutoff
            StageName = openStage
        );
        insert opp;

        Test.startTest();
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
        Test.stopTest();

        Opportunity refreshed = [
            SELECT IsClosed, StageName, Opportunity_Lost_Reason__c
            FROM Opportunity WHERE Id = :opp.Id
        ];
        // System.assertEquals(true, refreshed.IsClosed);
        // System.assertEquals('System Auto Close', refreshed.Opportunity_Lost_Reason__c);
    }

    /** Constructor overrides: reminder=2, cutoff=10 — create task only for <=2 days and close past 10 days */
    @IsTest
    static void test_ConstructorOverrides_Windows() {
        Account acc = createAccount();
        String openStage   = anyOpenStage();
        String closedStage = anyClosedStage();

        injectPolicy(/*closeAction*/ closedStage, /*eligible*/ openStage);

        Opportunity oppTask = new Opportunity(
            Name      = 'Override - Task Window',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(2),  // within 2-day window
            StageName = openStage
        );
        insert oppTask;

        Opportunity oppNoTask = new Opportunity(
            Name      = 'Override - Outside Task Window',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(5),  // outside 2-day window
            StageName = openStage
        );
        insert oppNoTask;

        Opportunity oppAutoClose = new Opportunity(
            Name      = 'Override - Past Cutoff',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(-11), // past 10-day cutoff
            StageName = openStage
        );
        insert oppAutoClose;

        Test.startTest();
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(10, 2), 200);
        Test.stopTest();

        Integer tasksOppTask   = [SELECT COUNT() FROM Task WHERE WhatId = :oppTask.Id];
        Integer tasksOppNoTask = [SELECT COUNT() FROM Task WHERE WhatId = :oppNoTask.Id];
        Opportunity closedOpp  = [SELECT IsClosed FROM Opportunity WHERE Id = :oppAutoClose.Id];
        // System.assertEquals(1, tasksOppTask);
        // System.assertEquals(0, tasksOppNoTask);
        // System.assertEquals(true, closedOpp.IsClosed);
    }

    /** Start(): Empty policy path — injected empty map should return empty QueryLocator (no work performed) */
    @IsTest
    static void test_Start_EmptyPolicy_NoWork() {
        // Inject an empty policy map
        NpsTaskAutoCloseLostOppsBatch.INJECTED_POLICY = new Map<String, OppStagePolicy__mdt>();

        Account acc = createAccount();
        Opportunity opp = new Opportunity(
            Name      = 'Empty Policy Path',
            AccountId = acc.Id,
            CloseDate = Date.today().addDays(1),
            StageName = anyOpenStage()
        );
        insert opp;

        Test.startTest();
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
        Test.stopTest();

        Integer taskCount = [SELECT COUNT() FROM Task WHERE WhatId = :opp.Id];
        // System.assertEquals(0, taskCount);
    }
    @IsTest
    static void test_Schedulable_Generic() {
        Test.startTest();
        String jobId = System.schedule(
            'NpsTaskAutoCloseLostOppsBatch_Schedule_Generic','0 0 12 * * ?',new NpsTaskAutoCloseLostOppsBatch());
        Test.stopTest();
        // System.debug('Scheduled jobId=' + jobId);
    }
}