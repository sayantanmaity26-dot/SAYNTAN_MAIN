/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : April 22nd, 2024
* Class Name      : AccountOnboardingTrackerMockResponse
* Summary         : This class handles mock response for AccountOnboardingTrackerCallout class
********************************************************************************************************************************************************/            
/*
* Revision History : April 22nd, 2024 Cognizant Technology Solutions IT Team (created)
 
*/
@isTest
global class AccountOnboardingTrackerMockResponse implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        // Create a mock HTTP response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);
        String responseBody ='{"logisticsCheck": "Completed", "logisticsComment": null, "logisticsCompletionDate": "2022-02-09T00:00:00","creditCompletionDate": "2022-02-09T00:00:00","mdSalesCheck": "Completed","mdSalesComment": "HM-no dupes at location (no equipment only accts), address validated, thank you!","mdSalesCompletionDate": "2022-02-09T00:00:00","sapAccountId": "0006647589","sapIdCreated": true,"sapIdCreatedDate": "2022-02-07T00:00:00","higherCustomerNumber": "0006647868","assignmentDate": "2022-02-09T00:00:00","taxStatus": "In Progress","priceBookStatus": "Failure", "creditLineApproval": "In Progress","discountSetup": "Not Completed","discountDate": "2022-02-09T00:00:00"}';
        res.setBody(responseBody);
        return res;
    }
}