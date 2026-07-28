/****************************************************************
* Author          : Cognizant Technology Solutions IT Team
* Created Date    : April 8, 2026
* Release		  : Release 9.5 NCPSL-24525
* Class Name      : DeleteOrderProductsApex
* Summary         : This class is used to delete the order line item for draft status
****************************************************************/
public with sharing class DeleteOrderProductsApex {

    public class OrderItemsResponse {
        @AuraEnabled public String orderMode;          // 'FG' or 'TA'
        @AuraEnabled public String recordTypeDevName;  // Needed for TAP vs TAR
        @AuraEnabled public List<OrderItem> items;
    }
    @AuraEnabled(cacheable=true)
    public static OrderItemsResponse fetchOrderItems(Id orderId) {

        OrderItemsResponse resp = new OrderItemsResponse();
        resp.items = new List<OrderItem>();

        if (orderId == null) {
            resp.orderMode = 'FG';
            return resp;
        }

        Order ord = [
            SELECT RecordType.DeveloperName
            FROM Order
            WHERE Id = :orderId
            LIMIT 1
        ];

        Set<String> TA_RECORD_TYPES = new Set<String>{
            'NCP_DRAFT_TAP_ORDER',
            'NCP_DRAFT_TAP_EVENT',
            'NCP_DRAFT_TAR_ORDER',
            'NCP_DRAFT_TAR_EVENT'
        };

        resp.orderMode =
            TA_RECORD_TYPES.contains(ord.RecordType.DeveloperName)
                ? 'TA'
                : 'FG';

        resp.recordTypeDevName = ord.RecordType.DeveloperName;

        resp.items = [
            SELECT Id,
                   Product2.Name,
                   SKU__c,
                   Active__c,
                   Quantity,
                   UnitPrice,
                   Discount__c,
                   Comped__c,
                   Usage__c,
                   Ownership_Status__c,
                   Refurbished_Item__c,
                   Ready_to_Submit__c
            FROM OrderItem
            WHERE OrderId = :orderId
            ORDER BY CreatedDate DESC
        ];

        return resp;
    }

    @AuraEnabled
    public static void deleteOrderItems(List<Id> orderItemIds) {
        if (orderItemIds == null || orderItemIds.isEmpty()) return;

        delete [
            SELECT Id
            FROM OrderItem
            WHERE Id IN :orderItemIds
        ];
    }
}