/*
 * @ Author        : Cognizant
 * @ Date Created  : 21/06/2021
 * @ Description   : Class is used in the GenerateReportPSSOrder.helper aura. Class is responsible for generating
 *                   the seasonal PSS Order report and Order creation.
 * @ Last Modified : 27/12/2021 NCPSL-16359
 */

public class GenerateReportPSSOrder {    
    
    public static Map<string,wrapperPss> mapAccPss{get;set;}
    
     /* 
    * @ Author           : Cognizant
    * @ Date Created     : 21/06/2021
    * @ Description      : This below method is used to processed the data for Seasonal PSS order report.
    * @ Input Parameters : 
    * @ juncId           : It is a String type variable and this parameter's value is passing from 
    * 			           GenerateReportPSSOrder.helper aura. This parameters contains all the junction object's record IDs for
    * 					   seasonal promotion.   
    * @ Output           : This method returns a list of wrapper which contains all the Kit and account details.
    */
    
    @AuraEnabled
    public static List<wrapperPss> getPSSOrderData(String juncId)
    {
        juncId = juncId.replace('[','').replace(']', '');
        List<String> junctionRecordId = juncId.split(',');
        
         /* 
         * @ Added by         : Cognizant
    	 * @ Date Created     : 27/12/2021
         * @ Description      : Added 3 fields in the below query for NCPSL-16359 in Minor release 4.2 2nd Sprint
         * @ Field 1          : Cold_Brew_Pre_scheduled_Venues__c
         * @ Field 2          : Cold_Foam_Pre_scheduled_Venues__c
         * @ Field 3          : Refreshers_Pre_scheduled_Venues__c 
		*/       
        List<PSSOrderJunctionObject__c> lstPssOrders=[SELECT Account__r.Id,Account__r.Pricebook_FinishedGoods__c,
                                                      Account__r.SAP_Ext_ID__c,Account__r.Name,toLabel(Account__r.Segment__c),
                                                      toLabel(Account__r.Banner__c),toLabel(Account__r.FSM__c),Account__r.Auto_SBUX_Brew_Venues__c,
                                                      Account__r.Auto_SBUX_Espresso_Venues__c,Account__r.Auto_Frappuccino_Venues__c,
                                                      Account__r.Cold_Brew_Pre_scheduled_Venues__c, 
                                                      Account__r.Cold_Foam_Pre_scheduled_Venues__c, 
                                                      Account__r.Refreshers_Pre_scheduled_Venues__c, 
                                                      Promo_season__c,Year__c,Unique_PO_Identifier__c,
                                                      Ship_Date__c,Shipping_charge__c,Kit__r.Name,ProgramType__c,Portion_Pack_Size__c,
                                                      Excluded_Banners__c,Excluded_FSMs__c,Excluded_Segments__c													  
                                                      FROM PSSOrderJunctionObject__c 
                                                      WHERE Id In :junctionRecordId
                                                      ORDER BY Account__r.SAP_Ext_ID__c ASC,Kit__r.Name ASC];
        if(!lstPssOrders.isEmpty())
        {
            mapAccPss=new Map<string,wrapperPss>();
            List<String> kitSizeCol=findDistincKit(lstPssOrders);
            Map<string,List<wrapperVenue>> mapAccKit=getKitDetailsAcc(lstPssOrders);
            List<wrapperVenue> kitCountTotal=getPSSAccKitSum(kitSizeCol,mapAccKit);
            for(PSSOrderJunctionObject__c tempPss:lstPssOrders)
            {
                if(!mapAccPss.ContainsKey(tempPss.Account__r.SAP_Ext_ID__c))
                {
                    mapAccPss.put(tempPss.Account__r.SAP_Ext_ID__c,new wrapperPss(tempPss.Account__r.Id,tempPss.Account__r.Pricebook_FinishedGoods__c,tempPss.Account__r.SAP_Ext_ID__c,tempPss.Account__r.Name,
                                                                                  tempPss.Account__r.Segment__c,tempPss.Account__r.Banner__c,tempPss.Account__r.Auto_SBUX_Brew_Venues__c,
                                                                                  tempPss.Account__r.Auto_SBUX_Espresso_Venues__c,
                                                                                  tempPss.Account__r.FSM__c,tempPss.Promo_season__c,tempPss.Year__c,tempPss.Unique_PO_Identifier__c,
                                                                                  tempPss.ship_Date__c,tempPss.Shipping_charge__c,kitSizeCol));
                    
                }
                
            }
            
            // Logic goes here
            if(!mapAccPss.isEmpty())
            {
                for(PSSOrderJunctionObject__c tempPss:lstPssOrders)
                {
                    if(mapAccKit.containsKey(tempPss.Account__r.SAP_Ext_ID__c))
                    {
                        mapAccPss.get(tempPss.Account__r.SAP_Ext_ID__c).Kit=mapAccKit.get(tempPss.Account__r.SAP_Ext_ID__c);
                        mapAccPss.get(tempPss.Account__r.SAP_Ext_ID__c).kitCountTotal=kitCountTotal;
                    }
                }
            }
            system.debug('mapAccPss :'+mapAccPss);
            
        }
        if(!mapAccPss.isEmpty())
            return mapAccPss.values();
        return null;
    }
    
    private static List<string> findDistincKit(List<PSSOrderJunctionObject__c> lstPssOrders)
    {
        List<string> kitname=new List<string>();
        for(PSSOrderJunctionObject__c tempPss: lstPssOrders)
        {
            if(!kitname.contains(tempPss.Kit__r.Name))
            {
                kitname.add(tempPss.Kit__r.Name);
            }
            
        }
        kitname.sort();
        system.debug('kitname :'+kitname);
        return kitname;
        
    }
    
    //Wrapper class to store PSS Order Data
    public class wrapperPss{
        @AuraEnabled public Id AccId{get;set;}
        @AuraEnabled public string AccPricebook{get;set;}
        @AuraEnabled public string SAPId{get;set;}
        @AuraEnabled public string AccName{get;set;}
        @AuraEnabled public string AccSegment{get;set;}
        @AuraEnabled public string AccBanner{get;set;}
        @AuraEnabled public string AccFSM{get;set;}
        @AuraEnabled public string PromoSeason{get;set;}
        @AuraEnabled public string Year{get;set;}
        @AuraEnabled public string UniquePO{get;set;}
        @AuraEnabled public Date Shipdate{get;set;}
        @AuraEnabled public string ShippingCharge {get;set;}
        @AuraEnabled public List<wrapperVenue> Kit {get;set;}
        //  @AuraEnabled public integer kitSum{get;set;}
        @AuraEnabled public decimal brewOnly {get;set;}
        @AuraEnabled public decimal expressoOnly{get;set;}
        @AuraEnabled public List<string> KitColumn {get;set;}
        @AuraEnabled public List<wrapperVenue> kitCountTotal{get;set;}
        
        public wrapperPss (Id AccId,string AccPricebook,string SAPId,string AccName,string AccSegment,string AccBanner,decimal brewonlyVenu,
                           decimal expressonlyVenu,string AccFSM,string PromoSeason,string Year,string UniquePO,date Shipdate, 
                           string ShippingCharge,List<string> dynamicCol)
        {
            this.AccId=AccId;
            this.AccPricebook=AccPricebook;
            this.SAPId=SAPId;
            this.AccName=AccName;
            this.AccSegment=AccSegment;
            this.AccBanner=AccBanner;
            this.AccFSM=AccFSM;
            this.PromoSeason=PromoSeason;
            this.Year=Year;
            this.UniquePO=UniquePO;
            this.Shipdate=Shipdate;
            this.ShippingCharge=ShippingCharge;           
            this.brewOnly=brewonlyVenu;
            this.expressoOnly=expressonlyVenu;
            this.KitColumn=dynamicCol;
            
        }
        
        public wrapperPss()
        {
            
        }
    }
    
    private static Map<string,List<wrapperVenue>> getKitDetailsAcc(List<PSSOrderJunctionObject__c> lstPssOrders)
    {
        
        Map<string,List<wrapperVenue>> mapAccKitVen=new Map<string,List<wrapperVenue>>();
 
        /* Commented this code for Jira ticket NCPSL-16359
         * 
         Map<String,Integer> mapEspressoFrap = new Map<String,Integer>();
         String espSenarioVal ='';
         Integer espressoVenueCount = 0;     
      
        for(PSSOrderJunctionObject__c tmpfrapEsp:lstPssOrders)
        {
            if(tmpfrapEsp.ProgramType__c=='Espresso/Frappuccino')
            {
                String frapMapKey = tmpfrapEsp.Account__r.SAP_Ext_ID__c+'#'
                    +tmpfrapEsp.Portion_Pack_Size__c+'#'
                    +tmpfrapEsp.Excluded_Banners__c+'#'
                    +tmpfrapEsp.Excluded_FSMs__c+'#'
                    +tmpfrapEsp.Excluded_Segments__c;
                mapEspressoFrap.put(frapMapKey,tmpfrapEsp.Account__r.Auto_Frappuccino_Venues__c!=null?Integer.valueOf(tmpfrapEsp.Account__r.Auto_Frappuccino_Venues__c):0);
            }
        }
        System.debug('mapEspressoFrap----> '+ mapEspressoFrap);*/
        
        for(PSSOrderJunctionObject__c tmpPss:lstPssOrders)
        {
            /*Commented this code for Jira ticket NCPSL-16359
             * 
             * espSenarioVal = tmpPss.Account__r.SAP_Ext_ID__c+'#' 
                +tmpPss.Portion_Pack_Size__c+'#'
                +tmpPss.Excluded_Banners__c+'#'
                +tmpPss.Excluded_FSMs__c+'#'
                +tmpPss.Excluded_Segments__c;*/
            
            if(!mapAccKitVen.containsKey(tmpPss.Account__r.SAP_Ext_ID__c))
            {
                
                if(tmpPss.ProgramType__c=='Brew Only')
                {
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue>{new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_SBUX_Brew_Venues__c!=null?
                                                                                                             Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Brew_Venues__c):0) }); 
                }
                if(tmpPss.ProgramType__c=='Espresso')
                {
                  /* Commented this code for Jira ticket NCPSL-16359
                     * 
                     * if(mapEspressoFrap.containsKey(espSenarioVal)){
					System.debug('espSenarioVal--> ' + espSenarioVal);
					espressoVenueCount = (tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0) 
																												- (mapEspressoFrap.get(espSenarioVal)) ;
					}
					else{
					espressoVenueCount = tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0;
					}*/
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue>{new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?
                        Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0)});
                }
                
                if(tmpPss.ProgramType__c=='Espresso/Frappuccino')
                {
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue> {new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_Frappuccino_Venues__c!=null?
                                                                                                              Integer.valueOf(tmpPss.Account__r.Auto_Frappuccino_Venues__c):0)});
                }
                
                /************** Added for Jira ticket NCPSL-16359 in Minor release 4.2 ***************/
                
                if(tmpPss.ProgramType__c=='Espresso/Cold Brew')
                {
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue> {new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Cold_Brew_Pre_scheduled_Venues__c!=null?
                                                                                                              Integer.valueOf(tmpPss.Account__r.Cold_Brew_Pre_scheduled_Venues__c):0)});
                }
                
                if(tmpPss.ProgramType__c=='Espresso/Cold Foam')
                {
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue> {new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Cold_Foam_Pre_scheduled_Venues__c!=null?
                                                                                                              Integer.valueOf(tmpPss.Account__r.Cold_Foam_Pre_scheduled_Venues__c):0)});
                }
                
                if(tmpPss.ProgramType__c=='Espresso/Refreshers')
                {
                    mapAccKitVen.put(tmpPss.Account__r.SAP_Ext_ID__c,new List<wrapperVenue> {new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Refreshers_Pre_scheduled_Venues__c!=null?
                                                                                                              Integer.valueOf(tmpPss.Account__r.Refreshers_Pre_scheduled_Venues__c):0)});
                }
                
                /************* End of addition for Jira ticket NCPSL-16359 in Minor release 4.2 **************/
                
            }
            else
            {
                List<wrapperVenue> wrapVenue=mapAccKitVen.get(tmpPss.Account__r.SAP_Ext_ID__c);
                if(tmpPss.ProgramType__c=='Brew Only')
                {
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_SBUX_Brew_Venues__c!=null?
                                                   Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Brew_Venues__c):0));
                }
                
                if(tmpPss.ProgramType__c=='Espresso')
                {
                     /* Commented this code for Jira ticket NCPSL-16359
                     * 
                     * if(mapEspressoFrap.containsKey(espSenarioVal)){
                    System.debug('espSenarioVal else--> ' + espSenarioVal);
                    espressoVenueCount = (tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0) - (mapEspressoFrap.get(espSenarioVal)) ;
                    }
                    else{                    
                    espressoVenueCount = tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0;
                    }*/
                    
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c!=null?
                                                    Integer.valueOf(tmpPss.Account__r.Auto_SBUX_Espresso_Venues__c):0));
                }
                
                if(tmpPss.ProgramType__c=='Espresso/Frappuccino')
                {
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Auto_Frappuccino_Venues__c!=null?
                                                   Integer.valueOf(tmpPss.Account__r.Auto_Frappuccino_Venues__c):0));
                }
                
                /************** Added for Jira ticket NCPSL-16359 in Minor release 4.2 ***************/
                
                if(tmpPss.ProgramType__c=='Espresso/Cold Brew')
                {
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Cold_Brew_Pre_scheduled_Venues__c!=null?
                                                   Integer.valueOf(tmpPss.Account__r.Cold_Brew_Pre_scheduled_Venues__c):0));
                }
                
                 if(tmpPss.ProgramType__c=='Espresso/Cold Foam')
                {
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Cold_Foam_Pre_scheduled_Venues__c!=null?
                                                   Integer.valueOf(tmpPss.Account__r.Cold_Foam_Pre_scheduled_Venues__c):0));
                }
                
                 if(tmpPss.ProgramType__c=='Espresso/Refreshers')
                {
                    wrapVenue.add(new wrapperVenue(tmpPss.Kit__r.Name,tmpPss.Account__r.Refreshers_Pre_scheduled_Venues__c!=null?
                                                   Integer.valueOf(tmpPss.Account__r.Refreshers_Pre_scheduled_Venues__c):0));
                }                
                
                /************* End of addition for Jira ticket NCPSL-16359 in Minor release 4.2 **************/
            }
        }
        
        return mapAccKitVen;
    }
    
    public class wrapperVenue
    {
        @AuraEnabled public string kitName{get;set;}
        @AuraEnabled public Integer kitQuantity{get;set;}
        public wrapperVenue(string kiName,Integer ktQuantity)
        {
            this.kitName=kiName;
            this.kitQuantity=ktQuantity;
        }
    }
    
    private static Integer getKitSumForAcc(List<Integer> lstKits)
    {
        integer sum=0;
        if(!lstKits.isEmpty())
        {
            for(integer element:lstKits)
            {
                sum+=element==null?0:element;
            }
            
        }
        return sum;
    }
    
    @AuraEnabled
    public static List<wrapperVenue> getPSSAccKitSum(List<String> dynamicCol,Map<string,List<wrapperVenue>> mapAccKit)
    {
        Map<string,integer> mapKitNameQuantity=new Map<string,integer>();
        List<wrapperVenue> lstTotal=new List<wrapperVenue>();
        if(!mapAccKit.isEmpty())
        {
            for(string sapId:mapAccKit.keySet())
            {
                List<wrapperVenue> venueAcc=mapAccKit.get(sapId);
                if(!venueAcc.isEmpty())
                {
                    for(wrapperVenue objVen:venueAcc)
                    {
                        if(!mapKitNameQuantity.containsKey(objVen.kitName))
                        {
                            mapKitNameQuantity.put(objVen.kitName,objVen.kitQuantity!=null?objVen.kitQuantity:0);
                        }
                        else{
                            integer sum=mapKitNameQuantity.get(objVen.kitName);
                            sum+=objVen.kitQuantity;
                            mapKitNameQuantity.put(objVen.kitName,sum);
                        }
                    }
                }
            }
        }       
        
        if(!mapKitNameQuantity.isEmpty())
        {  
            for(string str:mapKitNameQuantity.keySet())
            {
                lstTotal.add(new wrapperVenue(str,mapKitNameQuantity.get(str)));
            }
        }
        if(!lstTotal.isEmpty())
            return lstTotal;
        return null;
    }  
    
    public class PricebookDetails{
        
        public Id peicebookEntryId{get;set;}
        public String amount{get;set;}
        
        public pricebookDetails(Id peicebookEntryId,String amount)
        {
            this.peicebookEntryId=peicebookEntryId;
            this.amount=amount;
        }
    }
    
    /*
    * @ Author           : Cognizant
    * @ Date Created     : 21/06/2021
    * @ Description      : This below method is used to Create the orders for National Account PSS.
    * @ Input Parameters : 
    * @ orderParameter   : It is a string type parameter which contains all the product and account details. 
    * 					   Passing from GenerateReportPSSOrder.helper aura.    
    * @ Output           : void
    * @ Description      : The below method calls another method named as "createOrderDetails", which is used to create Orders 
    *            		   in an Asynchronous method/way. We are calling new batch class  "BatchPSSOrderCreation" from 
    * 					   "createOrderDetails" method to create orders. 
    */
    //*******NCPSL-18553 starts
    @AuraEnabled
    public static void createPSSOrder(String orderParameter,string orderDescSeasonal)
    {
        createOrderDetails(orderParameter,orderDescSeasonal);        
    }
      //*******NCPSL-18553 ends 
  
     //*******NCPSL-18553 starts
    public static void createOrderDetails(String orderParameter,string orderDescSeasonal)
    {
        List<wrapperPss> wrapperPssList = (List<wrapperPss>) JSON.deserialize(orderParameter, List<wrapperPss>.class);
        
        BatchPSSOrderCreation batchObj= new  BatchPSSOrderCreation(wrapperPssList,orderDescSeasonal);
        Database.executeBatch(batchObj, 100);
    } 
    //*******NCPSL-18553 ends
}