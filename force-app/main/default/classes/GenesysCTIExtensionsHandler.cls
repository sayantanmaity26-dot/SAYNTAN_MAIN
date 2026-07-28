/**
* Class Name: GenesysCTIExtensionsHandler
* Created By:Cognizant
* Requirement/Project Name:Release 7.1 Sprint 3: NCPSL-20848
* Description:Created to customize the screen pop for Genesys integration to display customer phone number on contact layout
*/
public class GenesysCTIExtensionsHandler {
    
    public static String handleScreenPop(Map<String, Object> screenPopData) {
        Map<String, Object> dataToReturn = new Map<String, Object>();
        Map<String, Object> interaction = new Map<String, Object>();
        Map<String, Object> attributeIVR = new Map<String, Object>();
        String orderAccNo;
        // Perform all null checks at the beginning
        if (screenPopData.containsKey('interaction')){
            interaction = (Map<String, Object>) screenPopData.get('interaction');
        }
        
        // Extract Interaction and Attributes
        if(interaction.containsKey('attributes')){
            attributeIVR = (Map<String, Object>) interaction.get('attributes');
        }
        
        // Extract Order Account Number and Phone Number
        if(attributeIVR.containsKey('Participant.CSA_Seattle_Nestle_Account')){
            
            orderAccNo = (String) attributeIVR.get('Participant.CSA_Seattle_Nestle_Account');
            System.debug('orderAccNo--' + orderAccNo);}
        else{
                orderAccNo='Null';
            }
        
        String phoneNumber = (String) screenPopData.get('searchValue');
        
        // Log whether we fetched a valid record
        if (String.isNotBlank(orderAccNo)) {
            System.debug('Getting ---> fetched record'); // Debug log for fetched record
        } else {
            System.debug('Getting ---> null'); // Debug log if no record found
        }
        List<List<sObject>> searchList = new List<List<sObject>>();
        
        if (String.isNotBlank(orderAccNo) && orderAccNo != 'Null') {
            searchList = [FIND :orderAccNo IN ALL FIELDS
                          RETURNING Account(SAP_Ext_ID__c), Order(SAP_Ext_ID__c)];
            String recId = '';
            
            if (!((Account[])searchList[0]).isEmpty()) {
                recId = ((Account[])searchList[0])[0].Id;
            } else if (!((Order[])searchList[1]).isEmpty()) {
                recId = ((Order[])searchList[1])[0].Id;
            }
            
            if (String.isNotBlank(recId)) {
                dataToReturn.put('url', recId);
                return JSON.serialize(dataToReturn);
            }
        }
        
        if ((String.isNotBlank(phoneNumber)) && (!searchList.isEmpty() ||orderAccNo == 'Null')) {
            searchList = [FIND :phoneNumber IN ALL FIELDS
                          RETURNING Account(Phone), Contact(HomePhone,OtherPhone,Phone),
                          Order(Phone__c), Quote(Phone), Case(ContactPhone), Lead(Phone)];
            Account[] searchAccounts = (Account[])searchList[0];
            Contact[] searchContacts = (Contact[])searchList[1];            
            Order[] searchOrders = (Order[])searchList[2];
            Quote[] searchQuotes = (Quote[])searchList[3];
            Case[] searchCases = (Case[])searchList[4];
            Lead[] searchLeads = (Lead[])searchList[5];
            
            Integer count = 0 + searchAccounts.size() + searchContacts.size() +
                searchOrders.size() + searchQuotes.size() + searchCases.size() + searchLeads.size();
            if (count == 0) {
                String contactRecTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('NCP_Contact').getRecordTypeId();
                 System.debug('contactRecTypeId--' + contactRecTypeId);
                System.debug('phoneNumber--' + phoneNumber);
               dataToReturn.put('url', 'lightning/o/Contact/new?recordTypeId=' + contactRecTypeId + '&defaultFieldValues=Phone=' + phoneNumber);
                //dataToReturn.put('defaultScreenPop', true );
            } else {
                dataToReturn.put('defaultScreenPop', true );
            }
        }
        return JSON.serialize(dataToReturn);
    }
}