/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : March 08, 2024
* Group           : Constant
* Class Name      : NCPConstants
* Summary         : This NCPConstants class is used to contain In Apex, Constants are class members, generally static, whose values can be initialized 
                    only once.A constant is a variable whose value cannot change once it has been assigned.
********************************************************************************************************************************************************/            
/*
* Revision History : March 08, 2024, 2024 Cognizant Technology Solutions IT Team (created)

*/
public class NCPConstants {
    
    //----Start-----//generateMG5BrandData
    public Static final string BANNER = 'B0009';
    public Static final String MGCREATE = '_C;';
    public Static final String MGDELETE = '_D;';
    public Static final String COMMA = ';';
    public Static final String EMPTY_STRING = '';
    public Static final string FRAPP_CREATE = 'U04_C;';
    public Static final string FRAPP_DELETE = 'U04_D;';
    public Static final string CUSTOMER_GROUP = 'T14';
    public Static final string SUCCESSFULL = 'Successful';
    //Removed BR_TEAVANA as a part of NCPSL-21755
    //Added BR_TEAVANA as part of NCPSL-24254
    public Static final string BR_TEAVANA = 'BR0005';
    public Static final string BR_SBUX = 'BR0004';
    //Removed BR_SBC,BR_0005 as a part of NCPSL-21755
    //Added BR_SBC,BR_0005 as part of NCPSL-24254
    public Static final string BR_SBC = 'BR0007';
    public Static final string BR_0005 = 'U00';
    public Static final string BR_0004 = 'U01';
    //Removed BR_0007 as a part of NCPSL-21755
    //Added BR_0007 as part of NCPSL-24254
    public Static final string BR_0007 = 'U02';
    public Static final string SALES_ORG = 'US03';
    public Static final string DIST_CHANNEL = '08';
    //----End-----//
    
    //----Start----//ContactUsCaseViaEmail 
     public Static final string ContactUs_Start_Text = 'Submitted Data:';
     public Static final string ContactUs_End_Text = 'EXPLORE';
     public Static final string NEW_LINE = '\n';
     public Static final string LINEBREAK = '<p><br></p>';
     public Static final string Your_Company_Name = 'Your Company Name';
     public Static final string Your_Email_Address = 'Your Email Address';
     public Static final string Your_Phone_Number = 'Your Phone Number';
     public Static final string Account_Number = 'Account Number';
     public Static final string Help_Topic = 'Help Topic';
     public Static final string Online_Order_ID = 'Online Order ID';
     public Static final string Order_Date = 'Order Date';    
     public Static final string How_Can_We_Help = 'How Can We Help?';
     public Static final string ISAR = 'ISAR';    
     public Static final string BA_QUEUE = 'Business Admin Queue';    
     public Static final string CSA_QUEUE = 'CSA QUEUE';   
     public Static final string QUEUE = 'Queue';
    
    //----End----//

    //Special Charaters//    
    public Static final String HYPHEN = '-';
    public Static final String BLANK_SPACE = ' ';
    //End//
    
    //Case Object Record Type
    public Static final string CASE_OBJECT = 'Case';
    public Static final string CASE_RECORDTYPE = 'NCP_Case';
    public Static final string CASE_NOT_PRESENT = 'Case not found in NCP';
    public Static final string PORTAL_CONTACTUS = 'Portal Contact Us';
    public Static final string REASON_ACCOUNT_SUPPORT = 'Account Support';
    public Static final string REASON_ORDER_SUPPORT = 'Order Support';
    public Static final string REASON_PRODUCT_QUESTIONS = 'Product Question';
    
    //Genesys Agent Report
    public Static final string GENESYS_SYSTEM = 'GENESYS SYSTEM';
    public Static final string NCP_CONTACT = 'NCP_Contact';
    public Static final string NULL_ATTIRBUTE = 'Null';    
    public Static final string SEARCH_VALUE = 'searchvalue';
    public Static final string GENESYS_IVR_FIELD = 'Participant.CSA_Seattle_Nestle_Account';
    public Static final string REPORT_OBJECT = 'Genesys_Performance_Logs__c';
    public Static final string AGENT_RECORDTYPE = 'Agent_Performance';
    public Static final string QUEUE_RECORDTYPE = 'Queue_Performance';
    public Static final string GENESYS = 'Genesys';
    public Static final string FAILED = 'Failed retriving interval-';
    public Static final string INTERVAL = '2024-04-02T00:00:00.000Z/2024-04-03T12:00:00.000Z';
    public Static final string TIMEFORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
    public Static final string DEFAULTPOPSCREEN = 'defaultScreenPop';
    public Static final string CSA_GENESYS_QUEUE = 'CSA_Seattle_Q';
    public Static final string TWAIT = 'tWait';
    public Static final string THANDLED = 'tHandle';
    public Static final string tTalk = 'tTalk';
    public Static final string tHeld = 'tHeld';
    public Static final string tAnswered = 'tAnswered';
    public Static final string tAcw = 'tAcw';    
    public Static final string nTransferred = 'nTransferred';    
    public Static final string nBlindTransferred = 'nBlindTransferred';    
    public Static final string nConsultTransferred = 'nConsultTransferred';
    
    
    //Order Status -- As a part of NCPSL-24844
    public static final string Submit_Order = 'Submit_Order';
    public static final string Ready_to_Submit = 'Ready to Submit';
    public static final string Draft = 'Draft';
    
    //Order Type ---- As a part of NCPSL-24844
    public static final string TA_Retrieval = 'TA_Retrieval';
    public static final string TA_Placement = 'TA_Placement';
    public static final string TA_Placement_Event = 'TA_Placement_Event';
    public static final string TA_Retrieval_Event = 'TA_Retrieval_Event';
    public static final string Pre_Scheduled_Shipment_Order = 'Pre-Scheduled_Shipment_Order';
    public static final string Finished_Goods = 'Finished_Goods';
    public static final string Finished_Goods_Sample = 'Finished_Goods_Sample';
    public static final string TA = 'TA';
    public static final string FG = 'FG';
        
    
    //Quote Record Types -- as a part of NCPSL-24844
    public static final string Quote_Finished_Goods = 'Quote_Finished_Goods';
    public static final string Quote_Trade_Asset = 'Quote_Trade_Asset';
    
    // ItemService TriggerContext Insert and Update -- as a part of NCPSL-24844
    public static final string trigger_Insert = 'Insert';
    public static final string trigger_Update = 'Update';
    
    public static final string check_Exception = 'Exception';
    public static final string check_Error = 'Error';
    public static final string HTML_BREAK = '<br />';
    public static final string NCP_Order_Submitted = 'NCP_Order_Submitted';

    
}