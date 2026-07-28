/**
*    @author :  Cognizant Technology solutions  
*    @description : Handler class to call respective pricing jobs based on the object Id
*	 @lastmodified : 14/12/2024
*/
public class priceUpdateHandler {
    @invocablemethod
    public static void updatePrice(List<string> recId)
    {
        Id recordId;
        String ObjectName;
        if(!recId.isEmpty()){
            
        	recordId = Id.valueOf(recId[0]);
            String sObjName = recordId.getSObjectType().getDescribe().getName();
            if(sObjName == 'Opportunity'){
            	Database.executeBatch(new snowflakePricingUpdateBatch(recId));
        	}	
            if(sObjName == 'Quote'){
                Database.executeBatch(new snowflakeQuotePricingUpdateBatch(recId));
            }
            if(sObjName == 'Order'){
                Database.executeBatch(new snowflakeOrderPricingUpdateBatch(recId));
            }
            //NCPSL-21754
            
            if(sObjName == 'Account'){
                Database.executeBatch(new RepresentativeAccountPricingUpdate(recId));
            }
        }
    }
}