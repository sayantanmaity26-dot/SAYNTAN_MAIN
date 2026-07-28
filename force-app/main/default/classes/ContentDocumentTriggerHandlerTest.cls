/**
*    @author :  Cognizant Technology solutions  
*    @description : Created as part of NCPSL-24209
*	 @lastmodified : 07/01/2026
           
*/
@isTest
private class ContentDocumentTriggerHandlerTest {

    @isTest
    static void testImageCleanupOnDelete() {
          List<Account> acs = NCP_testUtilityClasses.createAccounts();

        Venue__c testVenue = new Venue__c(
            Name = 'Test Venue',
            Account__c = acs[0].Id 
 );
        insert testVenue;

        ContentVersion cv1 = new ContentVersion(
            Title = 'Test Image 1',
            PathOnClient = 'test1.jpg',
            VersionData = Blob.valueOf('Test Content 1'),
            IsMajorVersion = true
        );
        ContentVersion cv2 = new ContentVersion(
            Title = 'Test Image 2',
            PathOnClient = 'test2.jpg',
            VersionData = Blob.valueOf('Test Content 2'),
            IsMajorVersion = true
        );
        insert new List<ContentVersion>{cv1, cv2};

        List<ContentVersion> cvs = [SELECT ContentDocumentId FROM ContentVersion WHERE Id IN (:cv1.Id, :cv2.Id)];
        Id docId1 = cvs[0].ContentDocumentId;
        Id docId2 = cvs[1].ContentDocumentId;

        testVenue.Image_1__c = docId1;
        testVenue.Image_2__c = docId2;
        testVenue.Image_Uploaded__c = true;
        update testVenue;

        Test.startTest();
        delete [SELECT Id FROM ContentDocument WHERE Id = :docId1];
        Test.stopTest();

        Venue__c updatedVenue = [SELECT Image_1__c, Image_2__c, Image_Uploaded__c FROM Venue__c WHERE Id = :testVenue.Id];
        
        System.assertEquals(null, updatedVenue.Image_1__c, 'Image_1__c should be cleared.');
        System.assertEquals(docId2, updatedVenue.Image_2__c, 'Image_2__c should still remain.');
        System.assertEquals(true, updatedVenue.Image_Uploaded__c, 'Checkbox should remain true because Image 2 exists.');

        delete [SELECT Id FROM ContentDocument WHERE Id = :docId2];

        updatedVenue = [SELECT Image_1__c, Image_2__c, Image_Uploaded__c FROM Venue__c WHERE Id = :testVenue.Id];
        System.assertEquals(false, updatedVenue.Image_Uploaded__c, 'Checkbox should be false when all images are gone.');
    }
}