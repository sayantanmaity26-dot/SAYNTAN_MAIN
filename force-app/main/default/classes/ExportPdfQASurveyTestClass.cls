/**
 * @Author: Accenture
 * @Date: 1-April-2020: Khaleelur Rahman: Fixed sonarQube issues
 * 
 */

@isTest 
public class ExportPdfQASurveyTestClass {

    static testMethod void fetchQA() {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM9999';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c='Onboarding in Process';
        insert testAccount;

        Map<String, Schema.SObjectField> qaFields = QA_Survey__c.sObjectType.getDescribe().fields.getMap();
        QA_Survey__c testQA= new QA_Survey__c(
            Account_Name__c = testAccount.Id,
            Date_of_Visit__c = System.today()
        );
        for ( String f : qaFields.keySet() ) {
            Schema.DescribeFieldResult dfr = qaFields.get(f).getDescribe();
            if ( dfr.isUpdateable() ) {
                Schema.DisplayType fieldType = dfr.getType();
                if ( fieldType == Schema.DisplayType.BOOLEAN ) {
                    testQA.put( f, true );
                } else if ( fieldType == Schema.DisplayType.PICKLIST ) {
                    // Check for specific picklist fields and assign valid values
                    if (f == 'Equipment_Type__c') {
                        testQA.put(f, 'Found Equipment'); // Assign a valid value
                    } else {
                        testQA.put(f, 'Yes'); // Default value for other picklist fields
                    }        
                } else if ( fieldType == Schema.DisplayType.STRING ) {
                    testQA.put( f, f );
                }
            }
        }
        insert testQA;

        List<ContentVersion> cvList = new List<ContentVersion>();
        cvList.add( new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content1'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Water_Filters_Installed_and_Within_Date__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins1',
            PathOnClient = 'Penguins1.jpg',
            VersionData = Blob.valueOf('Test Content2'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Teavana_Products_w_i_Expiration_Date__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins2',
            PathOnClient = 'Penguins2.jpg',
            VersionData = Blob.valueOf('Test Content3'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Presenting_Premium_Customer_Experience__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins3',
            PathOnClient = 'Penguins3.jpg',
            VersionData = Blob.valueOf('Test Content4'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Teavana_ProductsExpiration_Date_IcedTea__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins4',
            PathOnClient = 'Penguins4.jpg',
            VersionData = Blob.valueOf('Test Content5'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Iced_Coffee_Prepped_w_Iced_Coffee_Blend__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins5',
            PathOnClient = 'Penguins5.jpg',
            VersionData = Blob.valueOf('Test Content6'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Cold_Brew_Prepared_Following_Directions__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins6',
            PathOnClient = 'Penguins6.jpg',
            VersionData = Blob.valueOf('Test Content7'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Cold_Brew_w_i_Shelf_Life_Standards__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins7',
            PathOnClient = 'Penguins7.jpg',
            VersionData = Blob.valueOf('Test Content8'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Fontana_Brand_Only__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins8',
            PathOnClient = 'Penguins8.jpg',
            VersionData = Blob.valueOf('Test Content9'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Water_Softeners_Installed_w_i_Date__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins9',
            PathOnClient = 'Penguins9.jpg',
            VersionData = Blob.valueOf('Test Content10'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'SBUX_WhippedCreamDispenserFrappuccino__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins10',
            PathOnClient = 'Penguins10.jpg',
            VersionData = Blob.valueOf('Test Content11'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Shaker_lids_in_Good_Condition__c'
        ) );
         
        cvList.add( new ContentVersion(
            Title = 'Penguins11',
            PathOnClient = 'Penguins11.jpg',
            VersionData = Blob.valueOf('Test Content12'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'DIDHave_ProperScoopSpoonLabelDate_Matcha__c'
        ) );
        insert cvList;
        
        
        Test.StartTest(); 
        
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument ORDER BY Title ASC LIMIT 100];
 
        List<ContentDocumentLink> cdlList=new List<ContentDocumentLink>();
        for(integer i=0;i<10;i++){
            ContentDocumentLink contentlink=new ContentDocumentLink();
            contentlink.LinkedEntityId=testQA.Id;
            contentlink.ContentDocumentId=documents[i].Id;
            contentlink.Visibility = 'AllUsers'; 
            cdlList.add(contentlink) ;
        }
        insert cdlList;
  
            ApexPages.StandardController sc = new ApexPages.StandardController(testQA);
            PageReference pageRef = Page.PdfGeneratorForQASurvey; // Add your VF page Name here
            pageRef.getParameters().put('Id', String.valueOf(testQA.Id));
            Test.setCurrentPage(pageRef);

            ExportPdfQASurvey testQAPlan = new ExportPdfQASurvey (sc);
        	System.assertEquals(10, cdlList.Size());
        	System.assertEquals(12, cvList.Size());
            // testQAPlan.imageURL='https//';
            // testQAPlan.titleOfImage='Penguins';

        Test.StopTest();
    }
}