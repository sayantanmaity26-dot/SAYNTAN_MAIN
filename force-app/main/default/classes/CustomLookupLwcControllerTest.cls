/**
* Class Name: CustomLookupLwcControllerTest
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 3: AZDO-1456647
* Description:Controller class for the LWC Component.
*/
@IsTest(seeAllData=false)
private class CustomLookupLwcControllerTest {
    
    @testSetup
    static void setup() { 
        List<Account> lstAcc =  TestDataFactory.createAccounts();
        Account acc =[Select Id from Account where Name = 'Test Account0'];
        List<Opportunity> lstOpp = TestDataFactory.createOpportunities(acc.Id,null);
        lstOpp[0].Site_Readiness_Status__c = true;
        lstOpp[0].Recipient_Name__c = 'Abc';
        lstOpp[0].Recipient_Email__c = 'abc@test.com';
        update lstOpp;
        List<Quote> lstQuote = TestDataFactory.createQuotes(lstOpp[0].Id,acc.Id);
        List<Order> lstOrder = TestDataFactory.createOrdersWithSAPOrderNumber(acc.Id);
        lstOrder[0].OpportunityId = lstOpp[0].Id;
        update lstOrder;
        
        //Create Document
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.png';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.Image_Category__c = true;
        Insert cv;
        
        //Get Content Documents
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
        
        //Create ContentDocumentLink 
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = lstOpp[0].Id;
        cdl.ContentDocumentId = conDocId;
        cdl.shareType = 'V';
        Insert cdl;
    }
    @isTest
    static void fetchLookupDataTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Sobject> accObj = CustomLookupLwcController.fetchLookupData('Test Account','Account','');
            Account acc =[Select Id from Account where Name = 'Test Account0'];
            List<Sobject> oppObj = CustomLookupLwcController.fetchLookupData('test opp','Opportunity',acc.Id);
            Test.stopTest();
            System.assertEquals(5,accObj.size());
            System.assertEquals(1,oppObj.size());
        }
    }
    @isTest
    static void fetchDefaultRecordTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            Account acc =[Select Id from Account where Name = 'Test Account0'];
            Sobject accObj = CustomLookupLwcController.fetchDefaultRecord(acc.Id,'Account');
            Test.stopTest();
            System.assertEquals(acc.Id,accObj.Id);
        }
    }
    @isTest
    static void fetchOrderDataTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            List<Sobject> orderObj = CustomLookupLwcController.fetchOrderData(opplst[0].Id);
            Test.stopTest();
            System.assertEquals(1,orderObj.size());
        }
    }
    @isTest
    static void fetchQuoteDataTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            List<Sobject> orderObj = CustomLookupLwcController.fetchQuoteData(opplst[0].Id);
            Test.stopTest();
            System.assertEquals(1,orderObj.size());
            
        }
    }     
    @isTest
    static void fetchOppDataTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            List<Sobject> orderObj = CustomLookupLwcController.fetchOppData(opplst[0].Id);
            Test.stopTest();
            System.assertEquals(1,orderObj.size());
        }
    }
    @isTest
    static void updateInstallDateTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            CustomLookupLwcController.updateInstallDate(opplst[0].Id,String.valueOf(System.Today()),'Install');
            CustomLookupLwcController.updateInstallDate(opplst[0].Id,String.valueOf(System.Today()),'Schedule');
            Test.stopTest();
            System.assertEquals(System.today(),[Select Id,Pending_Installation_Date__c,Pending_Training_Date__c from Opportunity].Pending_Installation_Date__c);
            System.assertEquals(System.today(),[Select Id,Pending_Installation_Date__c,Pending_Training_Date__c from Opportunity].Pending_Training_Date__c);
        }
    }
    @isTest
    static void getRelatedFilesByRecordIdTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            Map<ID, ContentVersion> orderObj = CustomLookupLwcController.getRelatedFilesByRecordId(opplst[0].Id);
            Test.stopTest();
            System.assertEquals(1,orderObj.size());         
        }
    }
    @isTest
    static void updatePhotoStatusTest() {       
        ContentVersion contentRecord = [Select Id,Title from ContentVersion LIMIT 1];
        Test.startTest(); 
        CustomLookupLwcController.updatePhotoStatus(contentRecord.Id,'Validate');
        Test.stopTest();
        System.assertEquals(1,[Select COUNT() from ContentVersion where Photo_Status__c= 'Validate']);
    }
    @isTest
    static void updateVirtualTrainingTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            
            List<String> vType = new List<String>{'Espresso','General'};
                CustomLookupLwcController.updateVirtualTraining(opplst[0].Id,vType);
            Test.stopTest();
            System.assertEquals('Espresso;General',[Select Id,Virtual_Training_Type__c from Opportunity].Virtual_Training_Type__c);
        }
    }  
    @isTest
    static void negativeupdateVirtualTrainingTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id,ByPass_Validation_Rule__c,In_Person_Training__c from Opportunity];
            opplst[0].ByPass_Validation_Rule__c = opplst[0].ByPass_Validation_Rule__c? false: true;
            opplst[0].In_Person_Training__c = 'Yes';
            update opplst;
            List<String> vType = new List<String>{'Espresso','General'};
                try{
                    CustomLookupLwcController.updateVirtualTraining(opplst[0].Id,vType);
                }catch (Exception ex) {
                    //System.assertEquals('If In person Training is Yes,please fill the required field Training Date', ex.getMessage());
                }
            Test.stopTest();
        }
    } 
    @isTest
    static void negativeUpdateInstallDateTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id,ByPass_Validation_Rule__c,In_Person_Training__c from Opportunity];
            opplst[0].ByPass_Validation_Rule__c = opplst[0].ByPass_Validation_Rule__c? false: true;
            opplst[0].In_Person_Training__c = 'Yes';
            update opplst;
            List<String> vType = new List<String>{'Espresso','General'};
                try{
                    CustomLookupLwcController.updateInstallDate(opplst[0].Id,String.valueOf(System.Today()),'Install');
                }catch (Exception ex) {
                    //System.assertEquals('If In person Training is Yes,please fill the required field Training Date', ex.getMessage());
                }
            Test.stopTest();
        }
    }
    
    @isTest
    static void updateInstallationNoteTest(){
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            CustomLookupLwcController.updateInstallationNote(opplst[0].Id,'Abc');
            Test.stopTest();
            System.assertEquals('Abc',[Select Id,Note_SiteReadyForInstallaiotn__c from Opportunity].Note_SiteReadyForInstallaiotn__c);
        }
    }
    
    @isTest
    static void getChecklistRelatedFilesByRecordIdTest() {
        Profile profileId = [SELECT Id FROM Profile where Name='Data Migration' LIMIT 1];
        User thisUser = [SELECT Id, IsActive, ProfileId FROM User WHERE ProfileId =: profileId.Id And IsActive =True  Limit 1];   
        System.runAs(thisUser){
            Test.startTest(); 
            List<Opportunity> opplst =[Select Id from Opportunity];
            Quote q=new Quote();
            q.Name='Test';
            q.Status = 'Presented';
            q.OpportunityId=opplst[0].Id;
            q.Synced_with_Portal__c = True;
            insert q;
            Product2 p2 = new Product2();
            p2.Name='Test Product';
            p2.Productcode='111111';
            p2.IsActive = true;
            p2.Checklist_PowerForm_URL__c = 'http/abc.com';
            p2.SAP_Ext_Id__c='111111';
            insert p2;
            TA_Checklist__c ta = new TA_Checklist__c(Product__c=p2.Id,Opportunity__c = opplst[0].Id,Signing_Status__c ='Completed',Quote__c=q.Id);
            insert ta;
            
            Id conDocId = [SELECT ContentDocumentId FROM ContentVersion LIMIT 1].ContentDocumentId;
            //Create ContentDocumentLink 
            ContentDocumentLink cdl = New ContentDocumentLink();
            cdl.LinkedEntityId = ta.Id;
            cdl.ContentDocumentId = conDocId;
            cdl.shareType = 'V';
            Insert cdl;
            Map<ID, ContentVersion> orderObj = CustomLookupLwcController.getChecklistRelatedFilesByRecordId(opplst[0].Id);
            Test.stopTest();
            System.assertEquals(1,orderObj.size());         
        }
    }
    @isTest
    static void afterUpdateHandlerTest(){
        ContentVersion conVers = [SELECT Id,ContentDocumentId,Image_Category__c FROM ContentVersion];
        Test.startTest();  
        conVers.Image_Category__c = false;
        update conVers;
        Test.stopTest();
        System.assertEquals(0,[Select Id,Total_Images__c from Opportunity].Total_Images__c);
    }
}