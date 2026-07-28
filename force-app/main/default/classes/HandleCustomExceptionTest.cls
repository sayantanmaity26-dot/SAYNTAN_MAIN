/****************************************************************
* Author          :  Cognizant Technology Solutions IT Team
* Created Date    :  December 13, 2023
* Class Name      :  HandleCustomExceptionTest
* Group           :  Exception Log Creations
* Summary         :  This HandleCustomExceptionTest class is used to contain the logic and methods for code coverage of HandleCustomException Test class.
********************************************************************************************************************************************************/            
/*
* Revision History  :  December 13, 2023 Cognizant Technology Solutions IT Team (created)
 
*/
@isTest(SeeAllData=FALSE)
public class HandleCustomExceptionTest {
    @isTest
    public static void CreateAccount() {
        try {
            Account m = new Account();
            insert m;
        } catch (Exception e) {
            HandleCustomException.logException(e, 'Internal Exception', 'Salesforce to SAP MG5 Update', '001l600000lfi6EAAQ');
        }    
    } 
}