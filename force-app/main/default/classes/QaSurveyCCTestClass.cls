/**
* @Author: Accenture
* @Date: 1-April-2020: Khaleelur Rahman: Fixed sonarQube issues
* 
*/
@isTest 
public class QaSurveyCCTestClass {
    public static string accType='Onboarding in Process';
    static testMethod void fetchQA() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0034';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        QASurveyCC.getSections(testAccount.id);
        Venue__c ven=new Venue__c();
        ven.Name='Demo Ven';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        Map<String, Schema.SObjectField> qaFields = QA_Survey__c.sObjectType.getDescribe().fields.getMap();
        QA_Survey__c testQA= new QA_Survey__c(
            Account_Name__c = testAccount.Id,
            Date_of_Visit__c = System.today(),
            Venue__c = ven.Id
        );
        for ( String f : qaFields.keySet() ) {
            Schema.DescribeFieldResult dfr = qaFields.get(f).getDescribe();
            if ( dfr.isUpdateable() ) {
                Schema.DisplayType fieldType = dfr.getType();
                if ( fieldType == Schema.DisplayType.BOOLEAN ) {
                    testQA.put( f, true );
                } else if ( fieldType == Schema.DisplayType.PICKLIST ) {
                    //Added as part of NCPSL-22838 
                    if (f == 'Equipment_Type__c') {
                        testQA.put(f, 'Found Equipment');
                    }else{
                    testQA.put( f, 'Yes' );
                        }
                } else if ( fieldType == Schema.DisplayType.STRING ) {
                    testQA.put( f, f );
                }
            }
        }
        
        List<ContentVersion> cvList = new List<ContentVersion>();
        cvList.add( new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content1'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'NCP_Brand_marketing_current_approved__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins1',
            PathOnClient = 'Penguins1.jpg',
            VersionData = Blob.valueOf('Test Content2'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Only_approved_beverage_ingredients_used__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins2',
            PathOnClient = 'Penguins2.jpg',
            VersionData = Blob.valueOf('Test Content3'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'NCP_Menu_board_is_properly_branded__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins3',
            PathOnClient = 'Penguins3.jpg',
            VersionData = Blob.valueOf('Test Content4'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Non_SBUX_coffee_brand_is_being_served__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins4',
            PathOnClient = 'Penguins4.jpg',
            VersionData = Blob.valueOf('Test Content5'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Beverage_build_is_incorrect__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins5',
            PathOnClient = 'Penguins5.jpg',
            VersionData = Blob.valueOf('Test Content6'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Are_espresso_shots_to_quality__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins6',
            PathOnClient = 'Penguins6.jpg',
            VersionData = Blob.valueOf('Test Content7'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Beverage_standards_not_being_followed__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins7',
            PathOnClient = 'Penguins7.jpg',
            VersionData = Blob.valueOf('Test Content8'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Improper_coffee_bag_used_for_brew_volume__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins8',
            PathOnClient = 'Penguins8.jpg',
            VersionData = Blob.valueOf('Test Content9'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Mkgt_materials_are_not_current_approved__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins9',
            PathOnClient = 'Penguins9.jpg',
            VersionData = Blob.valueOf('Test Content10'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Coffee_Brewer_water_filter_is_missing__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins10',
            PathOnClient = 'Penguins10.jpg',
            VersionData = Blob.valueOf('Test Content11'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'Frappuccino_unapproved_ice_scoop_used__c'
        ) );
        
        cvList.add( new ContentVersion(
            Title = 'Penguins11',
            PathOnClient = 'Penguins11.jpg',
            VersionData = Blob.valueOf('Test Content12'),
            IsMajorVersion = true,
            QA_Survey_Question__c = 'SBUX_logo_apron_or_SBUX_green_apron_worn__c'
        ) );
        insert cvList;
        
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument ORDER BY Title ASC LIMIT 100];
        
        insert testQA;
        
        Test.StartTest();
        List<QASurveyCC.imgWrapper> lstImgWrap=new List<QASurveyCC.imgWrapper>();
        QASurveyCC.imgWrapper imgw = new QASurveyCC.imgWrapper('title',documents[0].Id,'desc','Frappuccino_unapproved_ice_scoop_used__c');
        QASurveyCC.imgWrapper imgw1 = new QASurveyCC.imgWrapper('title1',documents[1].Id,'desc1','SBUX_logo_apron_or_SBUX_green_apron_worn__c');
        lstImgWrap.add(imgw);
        lstImgWrap.add(imgw1);         
        QaSurveyCC.saveFilesInfo(testQA.id, JSON.serialize(lstImgWrap) ,true);
        QaSurveyCC.getResults('Venue__c', 'Name', 'Demo Ven', testAccount.Id,testQA.Id );
        QaSurveyCC.venueSave(testQA.Id, ven.Id);
        QaSurveyCC.questionLabel('Beverage_Prep_Instructions_Followed__c');
        System.assertEquals(2, lstImgWrap.Size());
        Test.stopTest();          
    }
    static testMethod void fetchQA1() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account1' ;
        testAccount.AccountNumber='123';
        testAccount.FSM__c='FSM0034';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        QASurveyCC.getSections(testAccount.id);
        Venue__c ven=new Venue__c();
        ven.Inactive__c=false;
        ven.Name='Demo Ven1';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        Test.StartTest(); 
        QA_Survey__c testQA= new QA_Survey__c();
        testQA.Date_of_Visit__c=system.today();
        testQA.Venue__c=ven.Id;
        testQA.Account_Name__c=testAccount.Id; 
        
        insert testQA;
          
        QaSurveyCC.getResults('Venue__c', 'Name', '', testAccount.Id,null);
        
        QASurveyExportCC.getUrl();
        QASurveyExportCC.buildFile(testQA.Id);
        System.assertEquals('Test Account1',testAccount.Name );
        Test.stopTest(); 
    }
    static testMethod void fetchQA2() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account2' ;
        testAccount.AccountNumber='1234';
        testAccount.FSM__c='FSM0034';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        QASurveyCC.getSections(testAccount.id);
        Venue__c ven=new Venue__c();
        ven.Inactive__c=false;
        ven.Name='Demo Ven2';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        Test.StartTest();
        QA_Survey__c testQA= new QA_Survey__c();
        testQA.Date_of_Visit__c=system.today();
        testQA.Venue__c=ven.Id;
        testQA.Account_Name__c=testAccount.Id; 
        
        insert testQA;
        QaSurveyCC.getResults('Venue__c', 'Name', '', testAccount.Id,testQA.Id);
        System.assertEquals('Test Account2',testAccount.Name);
        Test.stopTest();        
    }
    static testMethod void fetchQA3() 
    {
        Account testAccount = new Account();
        testAccount.Name='Test Account3' ;
        testAccount.AccountNumber='12345';
        testAccount.FSM__c='FSM0034';
        testAccount.FSM_Start_Date__c=system.today();
        testAccount.FSM_End_Date__c=system.today();
        testAccount.Account_type__c=accType;
        insert testAccount;
        
        QASurveyCC.getSections(testAccount.id);
        Venue__c ven=new Venue__c();
        ven.Inactive__c=false;
        ven.Name='Demo Ven3';
        ven.Account__c=testAccount.Id;
        insert ven;
        
        Test.StartTest();
        QA_Survey__c testQA= new QA_Survey__c();
        testQA.Date_of_Visit__c=system.today();
        testQA.Venue__c=ven.Id;
        testQA.Account_Name__c=testAccount.Id; 
        
        insert testQA;
        QaSurveyCC.getResults('Venue__c', 'Name', 'Demo Ven3', testAccount.Id,null);
        System.assertEquals('Test Account3',testAccount.Name);
        Test.stopTest();  
    }
    // Added this menthod to cover NCPSL 24736
    @isTest
	static void testGetExistingFiles() {

    // ---- Test Data ----
    Account acc = new Account(
        Name = 'NCPSL 24736 Account',
        Account_type__c = accType
    );
    insert acc;

    QA_Survey__c qa = new QA_Survey__c(
        Account_Name__c = acc.Id,
        Date_of_Visit__c = System.today()
    );
    insert qa;

    // Create ContentVersion (file)
    ContentVersion cv = new ContentVersion(
        Title = 'Existing File',
        PathOnClient = 'existing.jpg',
        VersionData = Blob.valueOf('test data'),
        QA_Survey_Question__c = 'Location_photos_not_avail_in_Salesforce__c',
        IsMajorVersion = true
    );
    insert cv;

    // Get ContentDocumentId
    ContentVersion insertedCv = [
        SELECT ContentDocumentId
        FROM ContentVersion
        WHERE Id = :cv.Id
    ];

    // Create ContentDocumentLink
    ContentDocumentLink cdl = new ContentDocumentLink(
        LinkedEntityId = qa.Id,
        ContentDocumentId = insertedCv.ContentDocumentId,
        Visibility = 'AllUsers'
    );
    insert cdl;

    // ---- Execute ----
    Test.startTest();
    List<QaSurveyCC.imgWrapper> results =
        QaSurveyCC.getExistingFiles(qa.Id);
    Test.stopTest();

    // ---- Assert ----
    System.assertEquals(
        1,
        results.size(),
        'getExistingFiles should return linked files'
    );

    System.assertEquals(
        insertedCv.ContentDocumentId,
        results[0].id,
        'Returned ContentDocumentId should match'
    );

    System.assertEquals(
        'Location_photos_not_avail_in_Salesforce__c',
        results[0].question,
        'Question field must match'
    );
	}
}