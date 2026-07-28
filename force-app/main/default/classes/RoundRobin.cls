/**
 * @Class Name: RoundRobin
 * @Created By: Cognizant
 * @Requirement/Project Name: Release 9.4 Sprint 2: NCPSL-24739 (6 april 2026)
 * @Description: Evenly Assigned User to Opportunities.
 */ 



public class RoundRobin {
    
    // In-memory cache
    private Map<String, List<Id>> campaignUsersMap = new Map<String, List<Id>>();
    private Map<String, Integer> campaignIndexMap = new Map<String, Integer>();
    private Map<String, OpportunityOwnerTracker__c> trackerMap = new Map<String, OpportunityOwnerTracker__c>();
    
    // Tracks the index at the START of the batch (before any getNextOwner calls)
    // Used in finish() to calculate the final index from confirmed successes only
    private Map<String, Integer> startingIndexMap = new Map<String, Integer>();

    // Counts how many successful new Opp conversions happened per brand
    // finish() uses this count (not the in-memory index) to persist the correct value
    private Map<String, Integer> confirmCountMap  = new Map<String, Integer>();

    
    
    
    private Set<String> confirmedBrands  = new Set<String>();
    
    /**
     * INIT - Call once per batch
     */
    public void init(Set<String> brands) {
        List<MicrositeUsers__mdt> users = [
            SELECT Campaign__c, UserId__c,Sequence__c
            FROM MicrositeUsers__mdt
            WHERE Campaign__c IN :brands
            ORDER BY Campaign__c, Sequence__c
        ];
    
        for (MicrositeUsers__mdt u : users) {
            if (!campaignUsersMap.containsKey(u.Campaign__c)) {
                campaignUsersMap.put(u.Campaign__c, new List<Id>());
            }
            campaignUsersMap.get(u.Campaign__c).add((Id)u.UserId__c);
        }

        List<OpportunityOwnerTracker__c> trackers = [
            SELECT Id, Campaign__c, LastIndex__c
            FROM OpportunityOwnerTracker__c
            WHERE Campaign__c IN :brands
        ];
        for (OpportunityOwnerTracker__c t : trackers) {
            trackerMap.put(t.Campaign__c, t);
            Integer idx = t.LastIndex__c != null ? Integer.valueOf(t.LastIndex__c) : 0;
            campaignIndexMap.put(t.Campaign__c, idx);

         // Snapshot starting index at init; finish() uses it to persist final index so failed conversions don’t consume slots

            startingIndexMap.put(t.Campaign__c, idx);
        }
    }
    
   // getNextOwner still increments in-memory for round robin distribution, but finish() independently saves index using startingIndex + confirmCount

    public Id getNextOwner(String brand) {
        if (!campaignUsersMap.containsKey(brand)) return null;
        List<Id> users = campaignUsersMap.get(brand);
        if (users.isEmpty()) return null;

        Integer index = campaignIndexMap.containsKey(brand) ? campaignIndexMap.get(brand) : 0;
        Id ownerId = users[index];

        // Still increment in-memory so the next lead in this batch gets the next owner
        index = Math.mod((index + 1), users.size());
        campaignIndexMap.put(brand, index);

        return ownerId;
    }
    
    
     // confirmAssignment() runs only after a successful Opp conversion, increments brand success counter, and finish() advances index based on that counter

    public Id confirmAssignment(String brand) {
     if (!campaignUsersMap.containsKey(brand)) return null;
        List<Id> users = campaignUsersMap.get(brand);
        if (users.isEmpty()) return null;

        Integer count    = confirmCountMap.containsKey(brand) ? confirmCountMap.get(brand) : 0;
        Integer startIdx = startingIndexMap.containsKey(brand) ? startingIndexMap.get(brand) : 0;

        // Correct index = starting index + how many have succeeded so far
        Integer correctIndex = Math.mod(startIdx + count, users.size());
        Id correctOwner = users[correctIndex];

        // Increment success count for next confirmation
        confirmCountMap.put(brand, count + 1);
        confirmedBrands.add(brand);

        return correctOwner;
    }

    
    
    // finish() now calculates finalIndex = (startingIndex + successCount) % totalUsers; failed conversions don’t advance index, within-batch rotation still works, only confirmed successes count toward saved index, and only brands with at least one success update the Custom Setting

    public void finish() {
        

        List<OpportunityOwnerTracker__c> updates = new List<OpportunityOwnerTracker__c>();

        for (String brand : confirmedBrands) {
            if (!trackerMap.containsKey(brand)) continue;

            List<Id> users        = campaignUsersMap.get(brand);
            Integer  startIdx     = startingIndexMap.containsKey(brand) ? startingIndexMap.get(brand) : 0;
            Integer  successCount = confirmCountMap.containsKey(brand)  ? confirmCountMap.get(brand)  : 0;

            // Final index is based only on how many conversions actually succeeded
            Integer finalIndex = Math.mod(startIdx + successCount, users.size());
            
           

            OpportunityOwnerTracker__c tracker = trackerMap.get(brand);
            tracker.LastIndex__c = finalIndex;
            updates.add(tracker);

        }

        if (!updates.isEmpty()) update updates;
    }

}