public class OrderSplitingHelper {
    @InvocableMethod(label='CheckDifferentEquipmentType')
    public static List<string> getOrderProductFromOrderId(List<Id> orderIds)
    {
        string isEquipmentTypeDifferent;
        if(!orderIds.isEmpty())
        {
            List<OrderItem> lstOrderProducts=[SELECT Equipment_Type__c,Id FROM OrderItem WHERE OrderId = :orderIds[0]];
            if(!lstOrderProducts.isEmpty())
            {
                for(OrderItem objtempProd:lstOrderProducts)
                {
                    for(OrderItem tempProduct:lstOrderProducts)
                    {
                        if(tempProduct.Equipment_Type__c==objtempProd.Equipment_Type__c)
                        {
                            isEquipmentTypeDifferent='same';                            
                        }
                        else{
                            isEquipmentTypeDifferent='differ';
                            break;
                        }
                    }
                    break;                    
                }
                if(isEquipmentTypeDifferent=='same')
                {
                    string strEquipmentType='';
                    for(OrderItem tempProduct:lstOrderProducts)
                    {
                        strEquipmentType=tempProduct.Equipment_Type__c;
                        break;
                    }
                    if(string.isNotBlank(strEquipmentType))
                    {
                        List<string> splitedVal=strEquipmentType.split(' ');  
                        if(splitedVal.size()>0)
                            strEquipmentType=splitedVal[0];                       
                    }
                    else
                         strEquipmentType='Specialty';
                    
                    isEquipmentTypeDifferent=strEquipmentType;
                }
                
            }
        }
        system.debug('Equipment Type :'+isEquipmentTypeDifferent);
        return new List<String>{isEquipmentTypeDifferent};
    }
}