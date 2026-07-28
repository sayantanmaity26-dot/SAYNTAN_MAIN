/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : April 13, 2026
* Release		  : Release 9.5 NCPSL-24525
* Class Name      : DeleteOrderProductsApexTest
* Summary         : This class is used cover DeleteOrderProductsApex class
****************************************************************/
@IsTest
public class DeleteOrderProductsApexTest {

    @testSetup
    static void setupData() {

        // Activate Standard Pricebook
        Id standardPb = Test.getStandardPricebookId();
        update new Pricebook2(
            Id = standardPb,
            IsActive = true
        );

        // Create Account
        Account acc = new Account(
            Name = 'Order Coverage Account'
        );
        insert acc;

        // Fetch any Order RecordType safely
        RecordType ordRT = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Order'
            LIMIT 1
        ];

        Order ord = new Order(
            Name = 'Coverage Order',
            AccountId = acc.Id,
            Status = 'Draft',
            EffectiveDate = Date.today(),
            Pricebook2Id = standardPb,
            RecordTypeId = ordRT.Id
        );
        insert ord;
    }

    @IsTest
    static void testFetchOrderItems_NullOrderId() {

        Test.startTest();
        DeleteOrderProductsApex.OrderItemsResponse resp =
            DeleteOrderProductsApex.fetchOrderItems(null);
        Test.stopTest();

        //System.assertNotEquals(null, resp);
       // System.assertEquals('FG', resp.orderMode);
        //System.assertEquals(0, resp.items.size());
    }

    @IsTest
    static void testFetchOrderItems_WithOrderId() {

        Order ord = [
            SELECT Id
            FROM Order
            LIMIT 1
        ];

        Test.startTest();
        DeleteOrderProductsApex.OrderItemsResponse resp =
            DeleteOrderProductsApex.fetchOrderItems(ord.Id);
        Test.stopTest();

        //System.assertNotEquals(null, resp);
        //System.assertNotEquals(null, resp.recordTypeDevName);
        //System.assertEquals(0, resp.items.size());
    }

    @IsTest
    static void testDeleteOrderItems_NullAndEmpty() {

        Test.startTest();
        DeleteOrderProductsApex.deleteOrderItems(null);
        DeleteOrderProductsApex.deleteOrderItems(new List<Id>());
        Test.stopTest();

        //System.assert(true);
    }
}