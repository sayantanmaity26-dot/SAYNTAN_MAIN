@isTest
global class claimsDetailsMockResponse implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        // Create a mock HTTP response
        HttpResponse res = new HttpResponse();
        //res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);
       String responseBody='{ "parentOrderNumber": 5412966863, "items": [ { "invoiceNumber": 9662580505, "items": [ { "orderNumber": "0683464261", "orderType": "ZCRQ", "billingBlock": "", "creditDebitMemoNumber": 9672094035, "invoiceDate": 20220610, "items": [ { "productName": "000000000012420915", "productCode": "SBUX Pike Place Rst Grnd 32x5oz US", "qty": 1, "amount": 126.28, "price": 126.28 }, { "productName": "000000000012421339", "productCode": "SBUX Coconut Milk Refrm 8x64oz US", "qty": 8, "amount": 345.69, "price": 43.21 } ] }, { "orderNumber": "0682849628", "orderType": "ZCRQ", "billingBlock": "", "creditDebitMemoNumber": 9669618323, "invoiceDate": 20220520, "items": [ { "productName": "000000000012411977", "productCode": "SBUX TEAVANA Chai Concentrate 6x32oz US", "qty": 2, "amount": 54.5, "price": 27.25 }, { "productName": "000000000012497528", "productCode": "SBUX Refreshers Base Strw Acai 6x1Lt US", "qty": 1, "amount": 70.85, "price": 70.85 } ] } ] } ] }'; 
        res.setBody(responseBody);
        return res;
    }
}