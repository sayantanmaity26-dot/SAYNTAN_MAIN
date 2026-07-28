/**
*    @author :  Cognizant Technology solutions  
*    @description : Created as part of NCPSL-23719
*	 @createdBy : oct 25, 2025
           
*/
@IsTest
private class FileUploadController_Test {

     
    private static Venue__c createTestVenue() {
        List<Account> acs = NCP_testUtilityClasses.createAccounts();
        
        Venue__c venue = new Venue__c(
            Name = 'Test Venue',
            Image_Uploaded__c = false,
            Account__c = acs[0].Id 
        );
        insert venue;
        return venue;
    }

    private static String createTestContent(String title, String fileName) {
        
        ContentVersion cv = new ContentVersion(
            Title = title,
            PathOnClient = fileName,
            VersionData = Blob.valueOf('Test Content')
        );
        insert cv;

        ContentVersion insertedCV = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        return insertedCV.ContentDocumentId;
    }

    @IsTest
    static void testUploadFilesBatch_NewFiles() {
        Venue__c testVenue = createTestVenue();
        String recordId = testVenue.Id;

        String type1_Value = 'Exterior Front of Location';
        String type2_Value = 'Approach to the Location';
        
        String docId1 = createTestContent('File 1 Title', 'File1.jpg');
        String docId2 = createTestContent('File 2 Title', 'File2.pdf');

        List<FileUploadController.FileUploadWrapper> wrappers = new List<FileUploadController.FileUploadWrapper>();

        FileUploadController.FileUploadWrapper wrapper1 = new FileUploadController.FileUploadWrapper();
        //added SBUX Compliance as part of NCPSL-24511
        wrapper1.fileName = 'SBUX Compliance File1.jpg';
        wrapper1.documentId = docId1;
        wrapper1.imageStatus = false;
        wrapper1.attachmentType = type1_Value; 
        wrappers.add(wrapper1);
        
        FileUploadController.FileUploadWrapper wrapper2 = new FileUploadController.FileUploadWrapper();
        wrapper2.fileName = 'File2.pdf';
        wrapper2.documentId = docId2;
        wrapper2.imageStatus = false;
        wrapper2.attachmentType = type2_Value; 
        wrappers.add(wrapper2);

        String fileWrappersJson = JSON.serialize(wrappers);

        Test.startTest();
        FileUploadController.uploadFilesBatch(recordId, fileWrappersJson);
        Test.stopTest();

        Venue__c updatedVenue = [SELECT Id, Image_1__c, Image_2__c, Image_3__c, Image_Uploaded__c,venue_open_date__c FROM Venue__c WHERE Id = :recordId];
        
        ContentVersion cv1 = [SELECT File_Category__c FROM ContentVersion WHERE ContentDocumentId = :docId1 ORDER BY CreatedDate DESC LIMIT 1];

        System.assertEquals(docId1, updatedVenue.Image_1__c, 'Image_1__c should be updated with docId1.');
        System.assertEquals(docId2, updatedVenue.Image_2__c, 'Image_2__c should be updated with docId2.');
        
        System.assertEquals(type1_Value, cv1.File_Category__c, 'ContentVersion File_Category__c should be updated with the attachment type value.');
        
        System.assertEquals(true, updatedVenue.Image_Uploaded__c, 'Image_Uploaded__c should be true.');
        
        Integer linkCount1 = [SELECT COUNT() FROM ContentDocumentLink WHERE ContentDocumentId = :docId1 AND LinkedEntityId = :recordId];
        System.assertEquals(1, linkCount1, 'A ContentDocumentLink should exist for docId1 and Venue record.');
    }

    @IsTest
    static void testUploadFilesBatch_DeleteOldAndUploadNew() {
        // Setup
        String type3_Value = 'Actual Functioning Execution of the Location';

        String oldDocId = createTestContent('Old File Title', 'OldFile.png');
        Venue__c testVenue = createTestVenue();
        testVenue.Image_3__c = oldDocId;
        update testVenue;

        ContentDocumentLink oldCdl = new ContentDocumentLink(
            ContentDocumentId = oldDocId,
            LinkedEntityId = testVenue.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert oldCdl;

        String recordId = testVenue.Id;

        
        String newDocId = createTestContent('New File Title', 'NewFile.mov');

     
        List<FileUploadController.FileUploadWrapper> wrappers = new List<FileUploadController.FileUploadWrapper>();
        
        FileUploadController.FileUploadWrapper wrapper = new FileUploadController.FileUploadWrapper();
        wrapper.fileName = 'NewFile.mov';
        wrapper.documentId = newDocId;
        wrapper.imageStatus = true; 
        wrapper.attachmentType = type3_Value;
        wrappers.add(wrapper);

        String fileWrappersJson = JSON.serialize(wrappers);

        Test.startTest();
        FileUploadController.uploadFilesBatch(recordId, fileWrappersJson);
        Test.stopTest();

        Venue__c updatedVenue = [SELECT Id, Image_3__c FROM Venue__c WHERE Id = :recordId];

        System.assertEquals(newDocId, updatedVenue.Image_3__c, 'Image_3__c should be updated with newDocId.');

        Integer oldDocCount = [SELECT COUNT() FROM ContentDocument WHERE Id = :oldDocId];
        System.assertEquals(0, oldDocCount, 'The old ContentDocument should be deleted.');
    }

    @IsTest
    static void testGetVenueImageNames() {
        String docId1 = createTestContent('Front Exterior Image', 'ext.jpg');
        String docId2 = createTestContent('Approach Photo', 'approach.png');

        Venue__c testVenue = createTestVenue();
        testVenue.Image_1__c = docId1;
        testVenue.Image_2__c = docId2;
        update testVenue;

        Test.startTest();
        Map<String, String> imageNames = FileUploadController.getVenueImageNames(testVenue.Id);
        Test.stopTest();

        System.assertEquals(2, imageNames.size(), 'Two image names should be returned.');
        System.assertEquals('Front Exterior Image', imageNames.get('image1'), 'The title for Image 1 should match.');
    }
}