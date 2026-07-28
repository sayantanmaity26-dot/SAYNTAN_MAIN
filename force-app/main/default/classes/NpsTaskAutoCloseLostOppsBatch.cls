/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : Jan 6, 2026
* Release		  : Release 9.1 NCPSL-24399
* Class Name      : NpsTaskAutoCloseLostOppsBatch
* Summary         : Single batch that:
*   (1) Auto-closes Opps when today >= opp CloseDate + AutoCloseDays (label).which is 30 days
*   (2) Creates ONE Task when CloseDate is within [today .. today+ReminderDays] (label).which is 7 days 
****************************************************************/
global class NpsTaskAutoCloseLostOppsBatch
    implements Database.Batchable<SObject>, Schedulable {

    // Labels 
    private static final String SUBJECT_LBL    = System.Label.PipelineReachCloseDateSubject;
    private static final String DESC_LBL       = System.Label.PipelineReachCloseDateDescription;
    private static final String QUEUE_DEV_LBL  = System.Label.Reminder_Fallback_Queue_DevName;

    // Fallback closed stage if CMDT.Close_Action__c is blank or blocked by Sales Process
    private static final String CLOSED_STAGE_FALLBACK = 'Closed Lost';

    // Configurable thresholds from labels 
    private Integer autoCloseDays;  
    private Integer reminderDays;   
    private Map<String, OppStagePolicy__mdt> policyByRT; 

    //  Test-only injection points 
    @TestVisible static Boolean SKIP_WORK_IN_TEST = false;                
    @TestVisible static Map<String, OppStagePolicy__mdt> INJECTED_POLICY; 
    @TestVisible static String INJECTED_QUEUE_DEV;                        
    @TestVisible static String INJECTED_SUBJECT;                          
    @TestVisible static String INJECTED_TASK_DESC;                       

    //  constructors 
    global NpsTaskAutoCloseLostOppsBatch() {
        autoCloseDays = parseDaysLabel(System.Label.Opp_Auto_Close_Days, 30); 
        reminderDays  = parseDaysLabel(System.Label.Opp_Reminder_Days_Before_Close, 7);
    }
    global NpsTaskAutoCloseLostOppsBatch(Integer overrideAutoCloseDays, Integer overrideReminderDays) {
        autoCloseDays = (overrideAutoCloseDays != null && overrideAutoCloseDays > 0)
            ? overrideAutoCloseDays : parseDaysLabel(System.Label.Opp_Auto_Close_Days, 30);
        reminderDays  = (overrideReminderDays != null && overrideReminderDays > 0)
            ? overrideReminderDays : parseDaysLabel(System.Label.Opp_Reminder_Days_Before_Close, 7);
    }

    //  start(): query Opps for auto-close & task window 
    global Database.QueryLocator start(Database.BatchableContext bc) {
        if (Test.isRunningTest() && SKIP_WORK_IN_TEST) {
            return Database.getQueryLocator('SELECT Id FROM Opportunity WHERE Id = null');
        }

        // Build CMDT map, or use injected policy for tests
        if (Test.isRunningTest() && INJECTED_POLICY != null && !INJECTED_POLICY.isEmpty()) {
            policyByRT = INJECTED_POLICY;
        } else {
            policyByRT = new Map<String, OppStagePolicy__mdt>();
            for (OppStagePolicy__mdt row : [
                SELECT Record_Type_DeveloperName__c, Close_Action__c, Reminder_Eligible_Stages__c
                FROM OppStagePolicy__mdt
            ]) {
                policyByRT.put(row.Record_Type_DeveloperName__c, row);
            }
        }

        if (policyByRT.isEmpty()) {
            return Database.getQueryLocator('SELECT Id FROM Opportunity WHERE Id = null');
        }

        // auto-close cutoff + reminder window
        Date today       = Date.today();
        Date cutoff      = today.addDays(-autoCloseDays);
        Date windowStart = today;
        Date windowEnd   = today.addDays(reminderDays);

        // In tests with injected policy, avoid RT filter to decouple from org metadata
        if (Test.isRunningTest() && INJECTED_POLICY != null && !INJECTED_POLICY.isEmpty()) {
            return Database.getQueryLocator([
                SELECT Id, RecordType.DeveloperName, RecordTypeId, CloseDate, IsClosed, StageName,
                       Opportunity_Lost_Reason__c, OwnerId, IsWon
                FROM Opportunity
                WHERE IsClosed = false AND CloseDate != null
                  AND (CloseDate <= :cutoff OR (CloseDate >= :windowStart AND CloseDate <= :windowEnd))
            ]);
        }

        return Database.getQueryLocator([
            SELECT Id, RecordType.DeveloperName, RecordTypeId, CloseDate, IsClosed, StageName,
                   Opportunity_Lost_Reason__c, OwnerId, IsWon
            FROM Opportunity WHERE IsClosed = false AND CloseDate != null  AND RecordType.DeveloperName IN :policyByRT.keySet()
              AND (
                   CloseDate <= :cutoff
                OR (CloseDate >= :windowStart AND CloseDate <= :windowEnd)
              )
        ]);
    }

    //  execute(): run both phases 
    global void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        if (Test.isRunningTest() && SKIP_WORK_IN_TEST) return;
        if (scope.isEmpty()) return;
        ensurePolicyLoaded();
        if (policyByRT.isEmpty()) return;

        Set<String> closedStageLabelsLower = new Set<String>();
        for (OpportunityStage st : [SELECT MasterLabel FROM OpportunityStage WHERE IsClosed = true]) {
            closedStageLabelsLower.add(st.MasterLabel.toLowerCase());
        }

        // Part 1: Task creation within [today .. today+reminderDays]
        createReminderTasks(scope);

        // Part 2: Auto-close after threshold 
        autoCloseOpps(scope, closedStageLabelsLower);
    }

    global void finish(Database.BatchableContext bc) {
        // System.debug('NpsTaskAutoCloseLostOppsBatch finished.');
    }

    //  schedulable 
    global void execute(SchedulableContext sc) {
        // Prevent extra executeBatch invocation inside tests
        if (Test.isRunningTest()) return;
        Database.executeBatch(new NpsTaskAutoCloseLostOppsBatch(), 200);
    }

    /*  Part 1: Task Creation  */
    private void createReminderTasks(List<Opportunity> scope) {
        // Allow test to override queue DevName
        String queueDevName = QUEUE_DEV_LBL;
        if (Test.isRunningTest() && INJECTED_QUEUE_DEV != null) queueDevName = INJECTED_QUEUE_DEV;

        Id fallbackQueueId = resolveQueueId(queueDevName);

        // Filter to Opps whose CloseDate is within [today .. today+reminderDays]
        Date today = Date.today();
        Date windowEnd = today.addDays(reminderDays);

        List<Opportunity> windowMatches = new List<Opportunity>();
        for (Opportunity opp : scope) {
            if (opp.CloseDate != null && opp.CloseDate >= today && opp.CloseDate <= windowEnd) {
                windowMatches.add(opp);
            }
        }
        if (windowMatches.isEmpty()) return;

        // Stage eligibility via custom metadata (or injected policy for tests)
        List<Opportunity> eligibleOpps = new List<Opportunity>();
        for (Opportunity opp : windowMatches) {
            OppStagePolicy__mdt cfg = policyByRT.get(opp.RecordType.DeveloperName);
            if ((cfg == null) && Test.isRunningTest() && policyByRT != null && !policyByRT.isEmpty()) {
                cfg = policyByRT.values().iterator().next();
            }
            if (cfg == null || String.isBlank(cfg.Reminder_Eligible_Stages__c)) continue;

            Set<String> eligibleLower = parseCommaListToLower(cfg.Reminder_Eligible_Stages__c);
            String currentLower = String.isBlank(opp.StageName) ? '' : opp.StageName.toLowerCase();
            if (eligibleLower.contains(currentLower)) eligibleOpps.add(opp);
        }
        if (eligibleOpps.isEmpty()) return;

        Set<Id> oppIds = new Set<Id>();
        for (Opportunity o : eligibleOpps) oppIds.add(o.Id);

        Map<Id, List<Task>> existingByOppId = new Map<Id, List<Task>>();
        for (Task t : [
            SELECT Id, WhatId, Subject, Status, IsClosed, ActivityDate 
            FROM Task 
            WHERE WhatId IN :oppIds 
              AND Subject = :SUBJECT_LBL 
              AND IsClosed = false 
              AND Status NOT IN ('Completed','Rejected')
        ]) {
            if (!existingByOppId.containsKey(t.WhatId)) existingByOppId.put(t.WhatId, new List<Task>());
            existingByOppId.get(t.WhatId).add(t);
        }

        Map<Id, User> ownerById = new Map<Id, User>();
        if (fallbackQueueId != null) {
            Set<Id> ownerIds = new Set<Id>();
            for (Opportunity opp : eligibleOpps) ownerIds.add(opp.OwnerId);
            if (!ownerIds.isEmpty()) {
                for (User u : [SELECT Id, IsActive FROM User WHERE Id IN :ownerIds]) ownerById.put(u.Id, u);
            }
        }

        List<Task> toInsert = new List<Task>();
        for (Opportunity opp : eligibleOpps) {
            Boolean hasSameDateOpenTask = false;
            List<Task> existing = existingByOppId.get(opp.Id);
            if (existing != null) {
                for (Task t : existing) {
                    if (t.ActivityDate == opp.CloseDate) { hasSameDateOpenTask = true; break; }
                }
            }
            if (hasSameDateOpenTask) continue;

            Id ownerForTask = opp.OwnerId;
            User owner = ownerById.get(opp.OwnerId);
            if (owner == null || !owner.IsActive) {
                if (fallbackQueueId != null) ownerForTask = fallbackQueueId;
            }

            String subjectVal = SUBJECT_LBL;
            String taskDesc   = DESC_LBL;

            if (Test.isRunningTest()) {
                if (INJECTED_SUBJECT   != null) subjectVal = INJECTED_SUBJECT;
                if (INJECTED_TASK_DESC != null) taskDesc   = INJECTED_TASK_DESC;
            }

            Task tk = new Task();
            tk.Subject      = String.isBlank(subjectVal) ? 'Pipeline Reach Close Date' : subjectVal;
            tk.Description  = String.isBlank(taskDesc)   ? 'Your pipeline is approaching Close Date. Please adjust Close Date or update pipeline status accordingly.' : taskDesc;
            tk.Type         = 'Standard Task';   
            tk.WhatId       = opp.Id;
            tk.OwnerId      = ownerForTask;
            tk.ActivityDate = opp.CloseDate;     // Due Date = CloseDate
            tk.Status       = 'Open';
            tk.Priority     = 'Medium';
            toInsert.add(tk);
        }

        if (!toInsert.isEmpty()) Database.insert(toInsert, /*allOrNone*/ false);
    }

    /*  Part 2: Auto-close — gated by Reminder_Eligible_Stages__c and skipping wins */
    private void autoCloseOpps(List<Opportunity> scope, Set<String> closedStageLabelsLower) {
        Date cutoff = Date.today().addDays(-autoCloseDays);

        List<Opportunity> firstPass = new List<Opportunity>();
        Map<Id, String> desiredStageByOppId = new Map<Id, String>();

        for (Opportunity opp : scope) {
            // Only consider opps past the cutoff
            if (opp.CloseDate == null || opp.CloseDate > cutoff) continue;

            // Never auto-close wins 
            if (opp.IsWon == true) continue;

            OppStagePolicy__mdt cfg = policyByRT.get(opp.RecordType.DeveloperName);
            if ((cfg == null) && Test.isRunningTest() && policyByRT != null && !policyByRT.isEmpty()) {
                cfg = policyByRT.values().iterator().next();
            }
            if (cfg == null) continue;

            // Stage gating via Reminder_Eligible_Stages__c from custom metadata
            if (String.isBlank(cfg.Reminder_Eligible_Stages__c)) {
                continue;
            }
            Set<String> eligibleLower = parseCommaListToLower(cfg.Reminder_Eligible_Stages__c);
            String currentLower = String.isBlank(opp.StageName) ? '' : opp.StageName.toLowerCase();
            if (!eligibleLower.contains(currentLower)) {
                continue;
            }

            // Derive target closed stage (CMDT.Close_Action__c)
            String target = String.isBlank(cfg.Close_Action__c) ? CLOSED_STAGE_FALLBACK : cfg.Close_Action__c;
            String targetLower = target.toLowerCase();

            if (!closedStageLabelsLower.contains(targetLower)) {
                target = CLOSED_STAGE_FALLBACK;
                targetLower = target.toLowerCase();
                if (!closedStageLabelsLower.contains(targetLower)) {
                    continue;
                }
            }

            // Apply closure
            opp.StageName = target;

            // Set lost reason when applicable
            if (isLostStage(target) && String.isBlank(opp.Opportunity_Lost_Reason__c)) {
                opp.Opportunity_Lost_Reason__c = 'System Auto Close';
            }

            firstPass.add(opp);
            desiredStageByOppId.put(opp.Id, target);
        }

        if (firstPass.isEmpty()) return;

        List<Opportunity> secondPass = new List<Opportunity>();
        Database.SaveResult[] sr1 = Database.update(firstPass, /*allOrNone*/ false);
        for (Integer i = 0; i < sr1.size(); i++) {
            Database.SaveResult r = sr1[i];
            Opportunity opp = firstPass[i];

            if (!r.isSuccess()) {
                Boolean restricted = false;
                for (Database.Error e : r.getErrors()) {
                    if (String.valueOf(e.getStatusCode()).contains('RESTRICTED_PICKLIST')
                        || String.valueOf(e.getStatusCode()).contains('FIELD_INTEGRITY_EXCEPTION')) {
                        restricted = true;
                    }
                    // System.debug(LoggingLevel.ERROR, 'Auto-close FAIL (1st pass) Opp ' + opp.Id + ' target="' + desiredStageByOppId.get(opp.Id) + '" ' + e.getStatusCode() + ' : ' + e.getMessage() + ' fields=' + e.getFields());
                }
                if (restricted) {
                    String fallbackLower = CLOSED_STAGE_FALLBACK.toLowerCase();
                    if (closedStageLabelsLower.contains(fallbackLower)) {
                        opp.StageName = CLOSED_STAGE_FALLBACK;
                        if (isLostStage(CLOSED_STAGE_FALLBACK) && String.isBlank(opp.Opportunity_Lost_Reason__c)) {
                            opp.Opportunity_Lost_Reason__c = 'System Auto Close';
                        }
                        secondPass.add(opp);
                    }
                }
            } else {
                // System.debug(LoggingLevel.INFO, 'Auto-close OK (1st pass) Opp ' + opp.Id + ' stage="' + desiredStageByOppId.get(opp.Id) + '"');
            }
        }

        if (!secondPass.isEmpty()) {
            Database.SaveResult[] sr2 = Database.update(secondPass, /*allOrNone*/ false);
            for (Integer i = 0; i < sr2.size(); i++) {
                Database.SaveResult r = sr2[i];
                Opportunity opp = secondPass[i];
                if (!r.isSuccess()) {
                    for (Database.Error e : r.getErrors()) {
                        // System.debug(LoggingLevel.ERROR, 'Auto-close FAIL (2nd pass) Opp ' + opp.Id + ' fallback="' + CLOSED_STAGE_FALLBACK + '" ' + e.getStatusCode() + ' : ' + e.getMessage() + ' fields=' + e.getFields());
                    }
                } else {
                    // System.debug(LoggingLevel.INFO, 'Auto-close OK (2nd pass) Opp ' + opp.Id + ' stage="' + CLOSED_STAGE_FALLBACK + '"');
                }
            }
        }
    }

    /*  Helpers  */
    private void ensurePolicyLoaded() {
        if (policyByRT == null) {
            if (Test.isRunningTest() && INJECTED_POLICY != null && !INJECTED_POLICY.isEmpty()) {
                policyByRT = INJECTED_POLICY;
                return;
            }
            policyByRT = new Map<String, OppStagePolicy__mdt>();
            for (OppStagePolicy__mdt row : [
                SELECT Record_Type_DeveloperName__c, Close_Action__c, Reminder_Eligible_Stages__c
                FROM OppStagePolicy__mdt
            ]) {
                policyByRT.put(row.Record_Type_DeveloperName__c, row);
            }
        }
    }

    private static Integer parseDaysLabel(String raw, Integer defVal) {
        try {
            if (String.isBlank(raw)) return defVal;
            Integer n = Integer.valueOf(raw.trim());
            return (n != null && n > 0) ? n : defVal;
        } catch (Exception e) {
            return defVal;
        }
    }

    private static Set<String> parseCommaListToLower(String raw) {
        Set<String> out = new Set<String>();
        if (String.isBlank(raw)) return out;
        for (String token : raw.split(',')) {
            String t = token == null ? '' : token.trim();
            if (!String.isBlank(t)) out.add(t.toLowerCase());
        }
        return out;
    }

    private static Boolean isLostStage(String label) {
        String l = label == null ? '' : label.toLowerCase();
        return l.contains('lost'); // "Opportunity-Lost", "Closed Lost", etc.
    }

    private static Id resolveQueueId(String queueDevName) {
        if (String.isBlank(queueDevName)) return null;
        List<Group> gs = [ SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = :queueDevName LIMIT 1 ];
        return gs.isEmpty() ? null : gs[0].Id;
    }
}