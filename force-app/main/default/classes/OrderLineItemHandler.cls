/*
 * @Author          Vinod Puvvada
 * @Date Created    17 th March , 2020
 * @Requirement		NCPSL-1912 Dynamically Create PriceBookEntry if not found in Salesforce
 * Description      This method will automatically create Pricebook Entrys records for Order Products, if and only if the Product does not have any
 * 					corresponding Pricebook Entry
 */
public class OrderLineItemHandler {
    public static void triggerHandler()
    {
        if (Trigger.isBefore)
        {
            if (Trigger.isDelete)
            {
                OrderItemServices.preventDelete( (Map<Id, OrderItem>)Trigger.oldMap );
            }

            if (Trigger.isInsert)
            {
                String strContext='Insert';
                System.debug('outside intg' );
                OrderItemServices orderItemSerObj = new OrderItemServices();     //Commented for NCPSL-15837
                orderItemSerObj.checkEquipmentTypeFromOrder(trigger.new , strContext);      //Commented for NCPSL-15837
               	if((System.label.NCP_Label_for_Item_Services_Class).contains(UserInfo.getName())){
                   System.debug('Before Insert cpi intg' );
                   	
                    OrderItemServices.addOrderProductsFromSAP(trigger.new , strContext);
               }
            }

            if (Trigger.isUpdate)
            {

                System.debug('Before Update' );
                String strContext='Update';
                OrderItemServices orderItemSerObj = new OrderItemServices();    //Commented for NCPSL-15837
                orderItemSerObj.checkEquipmentTypeFromOrder(trigger.new , strContext);  // Commented for NCPSL-15837
                if((System.label.NCP_Label_for_Item_Services_Class).contains(UserInfo.getName())){
                    System.debug('Before Insert cpi intg' );
                    //OrderItemServices.checkEquipmentTypeFromOrder(trigger.new , strContext);
                    OrderItemServices.addOrderProductsFromSAP(trigger.new , strContext);
                }
            }

        }

        if (Trigger.isAfter  && Trigger.isInsert && !Boolean_Order_Item.flag)
        {
            OrderItemServices.addChildsToBasketOrder(Trigger.new);
        }

    }


}