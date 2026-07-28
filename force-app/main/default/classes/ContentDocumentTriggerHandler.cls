/**
* Class Name: ContentDocumentTriggerHandler
* Created By: Cognizant
* Created Date: 07/01/2026
* Created as part of NCSPL-24209
*/
public class ContentDocumentTriggerHandler {
    public static void handleAfterDelete(List<ContentDocument> deletedVersions) {
        Set<Id> docIds = new Set<Id>();
        for (ContentDocument cv : deletedVersions) {
            docIds.add(cv.Id);
        }

        List<Venue__c> venuesToUpdate = [
            SELECT Id, Image_Uploaded__c, Image_1__c, Image_2__c, Image_3__c
            FROM Venue__c
            WHERE Image_1__c IN :docIds OR
                  Image_2__c IN :docIds OR
                  Image_3__c IN :docIds
        ];

            List<Venue__c> finalUpdates = new List<Venue__c>();

            for (Venue__c venue : venuesToUpdate) {
                Boolean requiresUpdate = false;

                if (venue.Image_1__c != null && docIds.contains(venue.Image_1__c)) {
                    venue.Image_1__c = null;
                    requiresUpdate = true;
                }
                if (venue.Image_2__c != null &&  docIds.contains(venue.Image_2__c)) {
                    venue.Image_2__c = null;
                    requiresUpdate = true;
                }
                if (venue.Image_3__c != null && docIds.contains(venue.Image_3__c)) {
                    venue.Image_3__c = null;
                    requiresUpdate = true;
                }
 
             
                if (requiresUpdate) {
                    Boolean isAnyFieldPopulated =
                        venue.Image_1__c != null ||
                        venue.Image_2__c != null ||
                        venue.Image_3__c != null;

                    venue.Image_Uploaded__c = isAnyFieldPopulated;
                    finalUpdates.add(venue);
                }
            }

            if (!finalUpdates.isEmpty()) {
                update finalUpdates;
            }
        }
}