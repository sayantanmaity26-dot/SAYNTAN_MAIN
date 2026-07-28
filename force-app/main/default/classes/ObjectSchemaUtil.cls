public class ObjectSchemaUtil {
    
    public static List<sObject> getCreatableFieldsSOQL(String objectName, List<Id> whereClause){
        
        String fieldsNames = '';
        for (Schema.SObjectField sObjectField : Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().fields.getMap().values()) {
            fieldsNames += sObjectField.getDescribe().getName() + ',';
        }
        if (fieldsNames.endsWith(','))
        {
            fieldsNames = fieldsNames.substring(0,fieldsNames.lastIndexOf(','));
        }
        string queryString= 'SELECT ' + fieldsNames + '  FROM ' +objectName +' Where Id IN: whereClause ' ;
        system.debug('queryString :'+queryString);
       // system.debug('Result :'+Database.query(queryString));
        return Database.query(queryString);
    }
    
}