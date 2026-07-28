/**
 * @Class Name: LeadConversionBatch
 * @Requirement/Project Name: Release 9.4 Sprint 1: NCPSL-24704
 * @Description: Converts Wyndham and Choice Leads via Round-Robin owner assignment, reusing existing Opportunities and preventing duplicate Tasks..
 */
global class LeadConversionBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    private RoundRobin rr;
    // Added as part of INC25616578
    // Holds users from MicrositeUsers__mdt per brand. Populated once in start() and reused
	// across all chunks (Database.Stateful). Used for Branch A task assignment only.
	private Map<String, List<Id>> brandUsersMap = new Map<String, List<Id>>();
    
    // Collects duplicate lead Ids (same Account+Brand) across all chunks; finish() fires a retry batch for these once — isRetryRun flag on that retry instance prevents any further recursion
    global Set<Id> duplicateLeadIds = new Set<Id>();
    global Boolean isRetryRun = false;
    
    // Retry run constructor — receives duplicate leads from Run 1; isRetryRun = true blocks any further batch spawning
    global LeadConversionBatch(Set<Id> retryLeadIds) {
        this.duplicateLeadIds = retryLeadIds;
        this.isRetryRun = true;
    }
    
    global LeadConversionBatch() {}
    
    /**
     * Finds all 'New' unconverted Wyndham/Choice Leads for normal runs.
     * On retry run, queries only the duplicate leads passed from Run 1.
     */
    global Database.QueryLocator start(Database.BatchableContext bc) {
        rr = new RoundRobin();
        rr.init(new Set<String>{'Wyndham','Choice'});
        // Added as part of INC25616578
        // Load all users per brand from MicrositeUsers__mdt — used only for Branch A task assignment.
		// Same data source the RR uses, but kept separately so Opp RR state stays untouched.
        for (MicrositeUsers__mdt u : [
            SELECT Campaign__c, UserId__c, Sequence__c
            FROM MicrositeUsers__mdt
            WHERE Campaign__c IN ('Wyndham', 'Choice')
            ORDER BY Campaign__c, Sequence__c
        ]) {
            if (!brandUsersMap.containsKey(u.Campaign__c)) {
                brandUsersMap.put(u.Campaign__c, new List<Id>());
            }
            brandUsersMap.get(u.Campaign__c).add((Id) u.UserId__c);
        }
        
        //   Retry run: query only the duplicate leads passed in
        if (!duplicateLeadIds.isEmpty()) {
            return Database.getQueryLocator([
                SELECT Id, FirstName, LastName, Email, Status, Campaign__c, Unit_Number__c, Banner__c, Account__c,
                toLabel(Banner__c) BannerLabel, Project_Type__c, toLabel(Project_Type__c) ProjectTypeLabel
                FROM Lead WHERE Id IN :duplicateLeadIds AND IsConverted = false
            ]);
        }
        
        // Existing query — untouched
        String wyndhamFilter = Label.Brand_Name_Wyndham + '%', choiceFilter = Label.Brand_Name_Choice + '%';
        return Database.getQueryLocator([
            SELECT Id, FirstName, LastName, Email, Status, Campaign__c, Unit_Number__c, Banner__c, Account__c,
            toLabel(Banner__c) BannerLabel, Project_Type__c, toLabel(Project_Type__c) ProjectTypeLabel
            FROM Lead WHERE IsConverted = false AND Status = 'New' 
            AND (Campaign__c LIKE :wyndhamFilter OR Campaign__c LIKE :choiceFilter)
        ]);
    }
    
    /**
     * Matches each Lead to its Account and converts them via Database.convertLead.
     */
    global void execute(Database.BatchableContext bc, List<Lead> scope) {
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave = dml.DuplicateRuleHeader.runAsCurrentUser = true;
        dml.OptAllOrNone = false;
        
        Map<String, List<Account>> accMap = getAccountMap(scope);
        List<Account> allAccounts = new List<Account>();
        for (List<Account> accList : accMap.values()) { allAccounts.addAll(accList); }
        
        Map<String, Id> contactMap = getContactMap(scope);
        Map<Id, List<Opportunity>> oppMap = getExistingOpps(allAccounts);
        Map<String, Wyndham_Phase_Mapping__mdt> wyndMap = new Map<String, Wyndham_Phase_Mapping__mdt>();
        for (Wyndham_Phase_Mapping__mdt m : [SELECT Banner__c, Phase__c, Close_Date__c FROM Wyndham_Phase_Mapping__mdt]) {
            wyndMap.put(m.Banner__c, m);
        }
        
        Map<String, String> translationMap = new Map<String, String>();
        for (Schema.PicklistEntry entry : Lead.Project_Type__c.getDescribe().getPicklistValues()) {
            translationMap.put(entry.getValue(), entry.getLabel());
            translationMap.put(entry.getLabel(), entry.getLabel());
        }
        
        LeadStatus convertedStatus = [SELECT ApiName FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        List<Lead> leadsToUpdate = new List<Lead>();
        List<Database.LeadConvert> conversions = new List<Database.LeadConvert>();
        Map<Id, Lead> leadRef = new Map<Id, Lead>();
        Map<Id, List<Opportunity>> matchedOppsMap = new Map<Id, List<Opportunity>>();
        Map<Id, String> leadBrandMap = new Map<Id, String>();
        Set<Id> leadsWithExistingContact = new Set<Id>();
        
        Map<String, Id> plannedBatchOppMap = new Map<String, Id>(), plannedBatchContactMap = new Map<String, Id>();
        Map<Id, Opportunity> temporaryBatchOppDetails = new Map<Id, Opportunity>();
        
        for (Lead l : scope) {
            String normUnit = l.Unit_Number__c != null ? l.Unit_Number__c.trim().toLowerCase() : null;
            List<Account> accList = accMap.get(normUnit);
            // NEW
            if (accList == null) continue; // no account in system → skip
            
            Account acc;
            if (accList.size() == 1) {
                // exactly 1 account → code associates it
                acc = accList[0];
            } else if (l.Account__c != null) {
                // multiple accounts → admin already set correct one → trust it
                acc = new Account(Id = l.Account__c);
            } else {
                // multiple accounts → admin not reviewed yet → skip
                continue;
            }
            
            l.Account__c = acc.Id; // works for both size=1 and admin-set
            leadsToUpdate.add(l);
            
            Boolean isWyndham = l.Campaign__c != null && l.Campaign__c.contains(Label.Brand_Name_Wyndham);
            String brand = isWyndham ? 'Wyndham' : 'Choice';
            String brandLabel = isWyndham ? Label.Brand_Name_Wyndham : Label.Brand_Name_Choice;
            String batchTrackingKey = acc.Id + '_' + brand;
            
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(l.Id);
            lc.setAccountId(acc.Id);
            lc.setConvertedStatus(convertedStatus.ApiName);
            
            // 1. Safe email handling prevents the literal "null" string bug
            String emailStr = l.Email != null ? l.Email : '';
            String cKey = (String.valueOf(l.FirstName) + String.valueOf(l.LastName) + emailStr).toLowerCase();
            
            if (contactMap.containsKey(cKey)) {
                lc.setContactId(contactMap.get(cKey));
                leadsWithExistingContact.add(l.Id);
            } else if (plannedBatchContactMap.containsKey(cKey)) {
                // Twin lead detected in the same chunk. Skip converting right now
                // and let the existing retry logic handle it safely in Run 2.
                duplicateLeadIds.add(l.Id);
                continue;
            } else {
                // Track that we are processing this name/email combo in this chunk
                plannedBatchContactMap.put(cKey, null);
            }
            
            List<Opportunity> brandOpps = new List<Opportunity>();
            if (oppMap.containsKey(acc.Id)) {
                for (Opportunity o : oppMap.get(acc.Id)) {
                    if (o.Campaign_Name__c != null && o.Campaign_Name__c.contains(brandLabel)) brandOpps.add(o);
                }
            }
            
            if (!brandOpps.isEmpty()) {
                lc.setOpportunityId(brandOpps[0].Id);
                lc.setOwnerId(brandOpps[0].OwnerId);
                matchedOppsMap.put(l.Id, brandOpps);
            } else if (plannedBatchOppMap.containsKey(batchTrackingKey)) {
                // Store as duplicate for retry batch, skip conversion now
                duplicateLeadIds.add(l.Id);
                continue;
            } else {
                Id ownerId1 = rr.getNextOwner(brand);
                lc.setOwnerId(ownerId1);
                leadBrandMap.put(l.Id, brand);
                
                String tName = isWyndham && wyndMap.containsKey(l.Banner__c)
                    ? 'Wyndham Rollout - ' + wyndMap.get(l.Banner__c).Phase__c + ' - ' + l.get('BannerLabel')
                    : l.Campaign__c + ' - ' + acc.Name;
                
                if (isWyndham && !wyndMap.containsKey(l.Banner__c)) continue;
                lc.setOpportunityName(tName);
                plannedBatchOppMap.put(batchTrackingKey, l.Id);
                temporaryBatchOppDetails.put(l.Id, new Opportunity(Name = tName, OwnerId = ownerId1));
            }
            conversions.add(lc);
            leadRef.put(l.Id, l);
        }
        
        if (!leadsToUpdate.isEmpty()) Database.update(leadsToUpdate, false);
        
        if (!conversions.isEmpty()) {
            Database.LeadConvertResult[] results = Database.convertLead(conversions, dml);
            for (Database.LeadConvertResult res : results) {
                if (!res.isSuccess()) continue;
                Lead origLead = leadRef.get(res.getLeadId());
                if (origLead != null) {
                    String cKey = (String.valueOf(origLead.FirstName) + String.valueOf(origLead.LastName) + String.valueOf(origLead.Email)).toLowerCase();
                    if (plannedBatchContactMap.containsKey(cKey) && plannedBatchContactMap.get(cKey) == null) plannedBatchContactMap.put(cKey, res.getContactId());
                }
                if (temporaryBatchOppDetails.containsKey(res.getLeadId())) temporaryBatchOppDetails.get(res.getLeadId()).Id = res.getOpportunityId();
            }
            handlePostConversion(results, leadRef, matchedOppsMap, wyndMap, translationMap, leadBrandMap, leadsWithExistingContact);
        }
    }
    
    /**
     * Post-conversion cleanup — updates Opp/Contact owners and creates follow-up Tasks if none exist.
     * confirmAssignment called per successful leader so Round Robin pointer advances correctly.
     */
    private void handlePostConversion(Database.LeadConvertResult[] results, Map<Id, Lead> leadRef, Map<Id, List<Opportunity>> matchedOppsMap, Map<String, Wyndham_Phase_Mapping__mdt> wyndMap, Map<String, String> translationMap, Map<Id, String> leadBrandMap, Set<Id> leadsWithExistingContact) {
        
        // confirmAssignment called per successful leader conversion, not once per brand.
        // Fixes Set<String> dedup bug that was assigning same Owner to all Opportunities.
        Map<Id, Id> leadConfirmedOwnerMap = new Map<Id, Id>();
        // Added as part of INC25616578
        // Caches the mod-picked task owner per lead so multiple matched Opps
		// under the same lead all get the same task assignee.
		Map<Id, Id> leadTaskOwnerCache = new Map<Id, Id>();
        
        
        for (Database.LeadConvertResult res : results) {
            if (!res.isSuccess()) continue;
            if (leadBrandMap.containsKey(res.getLeadId())) {
                leadConfirmedOwnerMap.put(res.getLeadId(), rr.confirmAssignment(leadBrandMap.get(res.getLeadId())));
            }
        }
        
        Set<Id> allOppIds = new Set<Id>();
        for (Database.LeadConvertResult res : results) {
            if (!res.isSuccess()) continue;
            if (res.getOpportunityId() != null) allOppIds.add(res.getOpportunityId());
            if (matchedOppsMap.containsKey(res.getLeadId())) {
                for (Opportunity o : matchedOppsMap.get(res.getLeadId())) { if (o.Id != null) allOppIds.add(o.Id); }
            }
        }
        if (allOppIds.isEmpty()) return;
        
        Map<Id, Opportunity> oppData = new Map<Id, Opportunity>([SELECT Id, Name, Account.Name, StageName, OwnerId, CloseDate, IsClosed FROM Opportunity WHERE Id IN :allOppIds]);
        Map<Id, Integer> openTaskCount = new Map<Id, Integer>();
        for (AggregateResult ar : [SELECT WhatId, COUNT(Id) cnt FROM Task WHERE WhatId IN :allOppIds AND IsClosed = false GROUP BY WhatId]) {
            openTaskCount.put((Id)ar.get('WhatId'), (Integer)ar.get('cnt'));
        }
        
        List<Task> tasksToInsert = new List<Task>();
        Map<Id, Opportunity> oppsToUpdate = new Map<Id, Opportunity>();
        Map<Id, Contact> contactsToUpdate = new Map<Id, Contact>();
        Set<Id> assignedTasksInBatch = new Set<Id>();
        
        for (Database.LeadConvertResult res : results) {
            if (!res.isSuccess()) continue;
            Lead l = leadRef.get(res.getLeadId());
            Boolean leadHasMatchedOpp = matchedOppsMap.containsKey(l.Id) && !matchedOppsMap.get(l.Id).isEmpty();
            
            //  use leadConfirmedOwnerMap per lead instead of confirmedOwners per brand
            Id correctOwner = (!leadHasMatchedOpp && leadConfirmedOwnerMap.containsKey(l.Id))
                ? leadConfirmedOwnerMap.get(l.Id)
                : null;
            
            if (correctOwner != null && res.getContactId() != null && !leadsWithExistingContact.contains(l.Id)) {
                contactsToUpdate.put(res.getContactId(), new Contact(Id = res.getContactId(), OwnerId = correctOwner));
            }
            
            Set<Id> targetOppIds = new Set<Id>();
            if (res.getOpportunityId() != null) targetOppIds.add(res.getOpportunityId());
            if (matchedOppsMap.containsKey(l.Id)) {
                for (Opportunity o : matchedOppsMap.get(l.Id)) { if (o.Id != null) targetOppIds.add(o.Id); }
            }
            
            for (Id oppId : targetOppIds) {
                Opportunity opp = oppData.get(oppId);
                if (opp == null) continue;
                
                if (!leadHasMatchedOpp) {
                    String pTypeLabel = String.isBlank((String)l.get('ProjectTypeLabel')) ? (translationMap.containsKey(l.Project_Type__c) ? translationMap.get(l.Project_Type__c) : l.Project_Type__c) : (String)l.get('ProjectTypeLabel');
                    Date oppCloseDate = opp.CloseDate;
                    
                    if (l.Campaign__c != null && l.Campaign__c.contains(Label.Brand_Name_Wyndham)) {
                        if (wyndMap.containsKey(l.Banner__c) && wyndMap.get(l.Banner__c).Close_Date__c != null) oppCloseDate = wyndMap.get(l.Banner__c).Close_Date__c;
                    } else if (l.Campaign__c != null && l.Campaign__c.contains(Label.Brand_Name_Choice)) {
                        try { oppCloseDate = Date.valueOf(Label.Choice_Close_Date); } catch (Exception e) { oppCloseDate = Date.today().addDays(90); }
                    }
                    
                    oppsToUpdate.put(opp.Id, new Opportunity(Id = opp.Id, OwnerId = (correctOwner != null ? correctOwner : opp.OwnerId), Description__c = pTypeLabel, Campaign_Name__c = l.Campaign__c, CloseDate = oppCloseDate));
                }
                
                Integer currentDbOpenTasks = openTaskCount.containsKey(opp.Id) ? openTaskCount.get(opp.Id) : 0;
                if (currentDbOpenTasks == 0 && !assignedTasksInBatch.contains(opp.Id)) {
                    Id tOwnerId = opp.OwnerId;
                    Date tDate = Date.today().addDays(10);
                    
                    if (!leadHasMatchedOpp) {
                        // Branch B — new Opp created. Existing logic untouched.
                        if (correctOwner != null) tOwnerId = correctOwner;
                        if (l.Campaign__c != null && l.Campaign__c.contains(Label.Brand_Name_Wyndham) && wyndMap.containsKey(l.Banner__c)) {
                            Wyndham_Phase_Mapping__mdt m = wyndMap.get(l.Banner__c);
                            if (m.Close_Date__c != null && m.Phase__c != null && Integer.valueOf(m.Phase__c.replaceAll('[^0-9]', '')) > 4) tDate = m.Close_Date__c;
                        }
                    } else {
                        // Added as part of INC25616578
                        // Branch A — existing Opp reused. Pick task owner from MDT user list using
                        // mod technique on Lead.Id hash. Cached per lead so all tasks for this lead
                        // (across multiple matched Opps) get the same assignee.
                        if (leadTaskOwnerCache.containsKey(l.Id)) {
                            tOwnerId = leadTaskOwnerCache.get(l.Id);
                        } else {
                            Boolean isWyndhamLead = l.Campaign__c != null && l.Campaign__c.contains(Label.Brand_Name_Wyndham);
                            String brand = isWyndhamLead ? 'Wyndham' : 'Choice';
                            List<Id> users = brandUsersMap.get(brand);
                            
                            if (users != null && !users.isEmpty()) {
                                Integer idx = Math.mod(Math.abs(String.valueOf(l.Id).hashCode()), users.size());
                                tOwnerId = users[idx];
                            }
                            // If users is null/empty, tOwnerId stays as opp.OwnerId (safe fallback).
                            
                            leadTaskOwnerCache.put(l.Id, tOwnerId);
                        }
                    }
                    
                    String taskDescription = 'Customer has initiated interest in ' + l.Campaign__c + '.\n' +
                        'Please reach out to this account and associated Contact.';
                    
                    tasksToInsert.add(new Task(WhatId = opp.Id, WhoId = res.getContactId(), OwnerId = tOwnerId, Status = 'Open', Priority = 'High', ActivityDate = tDate,
                    Subject = 'Microsite - ' + opp.Name + ' ' + opp.Account.Name,
                    Description = taskDescription
                        ));
                    assignedTasksInBatch.add(opp.Id);
                }
            }
        }
        
        if (!oppsToUpdate.isEmpty()) Database.update(oppsToUpdate.values(), false);
        if (!contactsToUpdate.isEmpty()) Database.update(contactsToUpdate.values(), false);
        if (!tasksToInsert.isEmpty()) Database.insert(tasksToInsert, false);
    }
    
    /**
     * Finds and groups existing Accounts from the database using
     * a clean, lowercase version of the Lead's Unit Number.
     */
    private Map<String, List<Account>> getAccountMap(List<Lead> leads) {
        Set<String> units = new Set<String>();
        for (Lead l : leads) { if (l.Unit_Number__c != null) units.add(l.Unit_Number__c.trim().toLowerCase()); }
        Map<String, List<Account>> accMap = new Map<String, List<Account>>();
        for (Account a : [SELECT Id, Name, Unit_Number__c FROM Account WHERE Unit_Number__c != null]) {
            String norm = a.Unit_Number__c.trim().toLowerCase();
            if (units.contains(norm)) {
                if (!accMap.containsKey(norm)) accMap.put(norm, new List<Account>());
                accMap.get(norm).add(a);
            }
        }
        return accMap;
    }
    
    /**
     * Looks up existing database Contacts by combining their First Name,
     * Last Name, and Email to ensure we find exact matches.
     */
    private Map<String, Id> getContactMap(List<Lead> leads) {
        Set<String> emails = new Set<String>();
        Boolean hasBlankEmail = false;
        
        for (Lead l : leads) { 
            if (l.Email != null) {
                emails.add(l.Email); 
            } else {
                hasBlankEmail = true;
            }
        }
        
        Map<String, Id> m = new Map<String, Id>();
        
        // 1. Build a dynamic query that checks for NULL emails if a lead has a blank email
        String query = 'SELECT Id, FirstName, LastName, Email FROM Contact WHERE Email IN :emails';
        if (hasBlankEmail) {
            query += ' OR Email = NULL';
        }
        
        // 2. Query the contacts and build the exact same safe cKey mapping
        for (Contact c : Database.query(query)) {
            String emailStr = c.Email != null ? c.Email : '';
            String cKey = (String.valueOf(c.FirstName) + String.valueOf(c.LastName) + emailStr).toLowerCase();
            m.put(cKey, c.Id);
        }
        return m;
    }
    
    /**
     * Fetches and organizes all pre-existing Opportunities that are
     * already linked to the target Accounts.
     */
    private Map<Id, List<Opportunity>> getExistingOpps(List<Account> accs) {
        Map<Id, List<Opportunity>> m = new Map<Id, List<Opportunity>>();
        for (Opportunity o : [SELECT Id, AccountId, Campaign_Name__c, StageName, OwnerId, CloseDate, IsClosed FROM Opportunity WHERE AccountId IN :accs]) {
            if (!m.containsKey(o.AccountId)) m.put(o.AccountId, new List<Opportunity>());
            m.get(o.AccountId).add(o);
        }
        return m;
    }
    
    /**
     * Fires a retry batch for duplicate leads collected during Run 1.
     * isRetryRun = true on retry instance ensures max 2 batch runs ever.
     */
    global void finish(Database.BatchableContext bc) {
        rr.finish();
        //  Fire retry batch only once, never from a retry run
        if (!duplicateLeadIds.isEmpty() && !isRetryRun) {
            Database.executeBatch(new LeadConversionBatch(duplicateLeadIds), 50);
        }
    }
    
    /**
     * Allows this batch class to be scheduled to run automatically
     * at set times or intervals in Salesforce.
     */
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new LeadConversionBatch(), 50);
    }
}