public without sharing class OrderServicesWoutSharing {
    
 @AuraEnabled
     public static string deleteDraftOrders(String oldOrd){            
           String errorMessage=null;
        //Added as part of NCPSL-9748 
        Profile pf= [Select Id from profile where Name='System Administrator'];           
            List<Order> ordList=new List<Order>();
       Id roleId = [select UserRoleId from User where Id =:userinfo.getUserId()].UserRoleId;
        System.debug('Current User roleId'+roleId);
         //get all of the roles underneath the user
        Set<Id> allSubRoleIds = getAllSubRoleIds(new Set<ID>{roleId});
         //get all of the ids for the users in those roles
        Map<Id,User> users = new Map<Id, User>([Select Id, Name From User where 
                                                UserRoleId IN :allSubRoleIds]);        
         System.debug('Old Order details-->'+oldOrd);
            Id oldOrdId=Id.valueOf( String.escapeSingleQuotes(oldOrd) );
            List<Order> ordDel=[Select id,status, createdbyid from order where id =:oldOrdId]; 
         system.debug('ordDel'+ordDel);
        for(Order ord:ordDel){           
            if(!('Draft').equalsIgnoreCase(ord.Status) && (!(('Ready to Submit').equalsIgnoreCase(ord.Status)))){
                errorMessage= 'statusError';
            }
           else if(ord.createdbyId!=UserInfo.getUserId() && UserInfo.getProfileId()!=pf.Id && (!users.containsKey(ord.createdbyId))) {            
                errorMessage= 'roleError';               
           }else{
               ordList.add(ord);
           }
        }
         if(ordList.size()>0){
          Database.DeleteResult dr = Database.delete(ordList[0],false);
         if (dr!=null && dr.isSuccess() ) {
              errorMessage=null;
         }
         }
         return errorMessage; 
     }
    
    //getAllSubRoleIds method Created as part of NCPSL-9748
   Private static Set<ID> getAllSubRoleIds(Set<ID> roleIds) { 
        try{
        Set<ID> currentRoleIds = new Set<ID>();    
        // get all of the roles underneath the passed roles
        for(UserRole userRole :[select Id from UserRole where ParentRoleId 
                                IN :roleIds AND ParentRoleID != null])
            currentRoleIds.add(userRole.Id);  
        if(currentRoleIds.size() > 0)
            currentRoleIds.addAll(getAllSubRoleIds(currentRoleIds));
             return currentRoleIds; 
    }catch(Exception e){
            System.debug('Inside Catch method '+e.getStackTraceString());
            return null;
        }
         
    }
   
    
}