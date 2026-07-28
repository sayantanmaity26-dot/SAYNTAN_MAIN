public class PSSDataPreview {
    
    
    
    static final string Excluded_Banner='Excluded_Banners__c';
    static final string Exclude_FSM='Excluded_FSMs__c';
    static final string Excluded_Segments='Excluded_Segments__c';
    
    
    
    public static Map<string,string> mapExcludedBanner {get; set;}  
    public static Map<string,string> mapExcludedFSM {get; set;}  
    public static Map<string,string> mapExcludedSegments {get; set;}  
    public static Map<string,List<NCP_Basket_Product__c>> mapKitvsKitProduct {get;set;}
    
    public static List<FetchVariable> wrapPSSDataList {get; set;}  
    
    @AuraEnabled
    public static List<FetchVariable> fetchwrapperDataPSS(string passDataPreview){  
        
        List<FetchVariable> pssDataInputList;
        Set<string> kitsIdsSet=new Set<string>();
        getPickListAPILabel(Excluded_Banner);
        getPickListAPILabel(Exclude_FSM);
        getPickListAPILabel(Excluded_Segments);
        
        if(string.isNotEmpty(passDataPreview))
        {
            pssDataInputList=new  List<FetchVariable>();
            system.debug('passDataPreview :'+passDataPreview);
            string formattedStringPSS =passDataPreview.substring(1, passDataPreview.length() - 1);
            system.debug('removedString :'+formattedStringPSS);
            pssDataInputList = (List<FetchVariable>) JSON.deserialize(formattedStringPSS, List<FetchVariable>.class);
            
        }
        if(pssDataInputList!=null && !pssDataInputList.isEmpty())
        {
            wrapPSSDataList=new List<FetchVariable>();
            wrapPSSDataList=pssDataInputList;
        }
        
       
    
        system.debug('wrapPSSDataList :'+wrapPSSDataList);  
        
        //For loop to find out unique Kit Ids
        for(FetchVariable itr:wrapPSSDataList)
        {
            if(!kitsIdsSet.contains(itr.KitDetails))
                kitsIdsSet.add(itr.KitDetails);
            
        }
        fetchKitAndProductDetails(kitsIdsSet);
        
        //For loop to prepare data to show to page 
        for(FetchVariable itr:wrapPSSDataList)
        {
            itr.ExcludedBannerLabelName=parsePickListlabels(itr.ExcludedBanner,Excluded_Banner);
            itr.ExcludedFSMLabelName=parsePickListlabels(itr.ExcludedFSM,Exclude_FSM);
            itr.ExcludedSegmentsLabelName=parsePickListlabels(itr.ExcludedSegments,Excluded_Segments);
            itr.KitDetailswithQuantity=mapKitvsKitProduct.get(itr.KitDetails);
        }
        
        return wrapPSSDataList;
    }
    
    //Method to fetch API and Label for Picklist
    private static void getPickListAPILabel(String strPicklistField)
    {
        String strObjectName = 'Account';        
        Map<String, String> mapPickListValues = new Map<String, String>();
        Schema.SObjectType objSobjectType = Schema.getGlobalDescribe().get(strObjectName);
        Schema.DescribeSObjectResult objDescribeSobject = objSobjectType.getDescribe();
        Map<String, Schema.SObjectField> mapFields = objDescribeSobject.fields.getMap();
        List<Schema.PicklistEntry> lstPickListValues = mapFields.get(strPicklistField).getDescribe().getPickListValues();
        
        if(strPicklistField==Excluded_Banner){
            mapExcludedBanner=new Map<string,string>();
            for (Schema.PicklistEntry objPickList : lstPickListValues) {
                mapExcludedBanner.put(objPickList.getValue(), objPickList.getLabel());
                
            }
        }
        
        if(strPicklistField==Exclude_FSM){
            mapExcludedFSM=new Map<string,string>();
            for (Schema.PicklistEntry objPickList : lstPickListValues) {
                mapExcludedFSM.put(objPickList.getValue(), objPickList.getLabel());                
            }
        }
        
        if(strPicklistField==Excluded_Segments){
            mapExcludedSegments=new Map<string,string>();
            for (Schema.PicklistEntry objPickList : lstPickListValues) {
                mapExcludedSegments.put(objPickList.getValue(), objPickList.getLabel());               
            }
        }
    }
    
    //Method used to get the label name from api name and converts to semicolon delimitted format
    private static string parsePickListlabels(string apiValues,string picklistName)
    {
        List<string> seperatedApiVal;
        List<string> seperatedLabelVal;
        if(string.isNotEmpty(apiValues))
        {
            seperatedApiVal=apiValues.split(';');	
        }
        if(seperatedApiVal!=null && !seperatedApiVal.isEmpty())
        {
            seperatedLabelVal=new List<string>();
            if(picklistName==Excluded_Banner)
            {
                for(String apiSingle:seperatedApiVal)
                {
                    seperatedLabelVal.add(mapExcludedBanner.get(apiSingle));
                }
            }
            
            else if (picklistName==Exclude_FSM)
            {
                for(String apiSingle:seperatedApiVal)
                {
                    seperatedLabelVal.add(mapExcludedFSM.get(apiSingle));
                }
            }
            
            else if (picklistName==Excluded_Segments)
            {
                for(String apiSingle:seperatedApiVal)
                {
                    seperatedLabelVal.add(mapExcludedSegments.get(apiSingle));
                }
            }
            
        }
        if (!seperatedLabelVal.isEmpty())
        {
            return String.join(seperatedLabelVal,';');
        }
        return null;
    }
    
    //Get KIT Name and Product Details
    private static Map<string,List<NCP_Basket_Product__c>> fetchKitAndProductDetails(Set<string> kitsIdsSetParams)
    {
        
        if(!kitsIdsSetParams.isEmpty())
        {
            List<NCP_Basket_Product__c>  basketProductList=new List<NCP_Basket_Product__c>();
            basketProductList=[SELECT Name,Basket_Name__r.Name,Basket_Name__r.Id,Product_Name__r.Name,Quantity__c 
                               FROM NCP_Basket_Product__c WHERE Basket_Name__c IN: kitsIdsSetParams];//'01t3i000008tFKkAAM']
            if(!basketProductList.isEmpty())
            {
                mapKitvsKitProduct=new Map<string,List<NCP_Basket_Product__c>>();
                for(NCP_Basket_Product__c itrBasket:basketProductList)
                {
                    if(!mapKitvsKitProduct.containsKey(itrBasket.Basket_Name__r.Id))
                        mapKitvsKitProduct.put(itrBasket.Basket_Name__r.Id,new List<NCP_Basket_Product__c>{itrBasket});
                    else
                        mapKitvsKitProduct.get(itrBasket.Basket_Name__r.Id).add(itrBasket);
                }
            }
            
        }
        return mapKitvsKitProduct;
    }
    
}