public class convertQuoteToOrderHelper {
    private static void createOrder(Map<string,List<QuoteLineItem>> mapSingleEuipType,List<QuoteLineItem> blankEquipmentType,Order daOrder,List<String>inactivePbes,Quote daQuote)
    {
        //Decalring Drip,Espesso,Specilty QuoteLineItem
        List<QuoteLineItem> dripItemQutote = new List<QuoteLineItem>();        
        List<QuoteLineItem> espreItemQutote = new List<QuoteLineItem>();        
        List<QuoteLineItem> specItemQutote = new List<QuoteLineItem>();        
        
        //Decalring Drip,Espesso,Specilty OrderItem
        List<OrderItem> DripItem = new List<OrderItem>();        
        List<OrderItem> EspreItem = new List<OrderItem>();        
        List<OrderItem> SpecItem = new List<OrderItem>();
        
        List<Order> orderRecList = new List<Order>();
        List<OrderItem> ListOfOrderItem = new List<OrderItem>();
        
        System.debug('mapSingleEuipType:: '+mapSingleEuipType+'#'+mapSingleEuipType.size()); 
        System.debug('blankEquipmentType:: '+blankEquipmentType+'#'+blankEquipmentType.size()); 
        System.debug('daOrder:: '+daOrder); 
        System.debug('daQuote:: '+daQuote); 
        
        
        
        if(mapSingleEuipType!=null && mapSingleEuipType.size()>0)
        {
            System.debug('In line 26'); 
            for(string equipmentType:mapSingleEuipType.Keyset())
            {
                System.debug('equipmentType 29 :'+equipmentType); 
                if(equipmentType.trim().equalsIgnoreCase('DRIP'))
                    dripItemQutote.addAll(mapSingleEuipType.get(equipmentType));
                else if(equipmentType.trim().equalsIgnoreCase('Espresso'))
                    espreItemQutote.addAll(mapSingleEuipType.get(equipmentType));
                else if(equipmentType.trim().equalsIgnoreCase('Specialty'))
                    specItemQutote.addAll(mapSingleEuipType.get(equipmentType));
            }			
            
        }
        if(blankEquipmentType.size()>0)
        {
            System.debug('blankEquipmentType 41 :'+blankEquipmentType+'#'+blankEquipmentType);
            if(dripItemQutote.size()>0)
                dripItemQutote.addAll(blankEquipmentType);
            else if(espreItemQutote.size()>0)
                espreItemQutote.addAll(blankEquipmentType);
            else if(specItemQutote.size()>0)
                specItemQutote.addAll(blankEquipmentType);
            else
                specItemQutote.addAll(blankEquipmentType);				
            
        }
        //Add to Drip OrderLineItem
        if(dripItemQutote.size()>0)
        {
            System.debug('dripItemQutote 55 :'+dripItemQutote+'#'+dripItemQutote.size());
            for(QuoteLineItem drip:dripItemQutote)
            {
                DripItem.add(new OrderItem(PriceBookEntryId = drip.PriceBookEntryId,Usage__c=drip.Ownership_Status__c,UnitPrice=drip.UnitPrice,
                                           Quantity=drip.Quantity,Comped__c=false));
                System.debug('DripItem 60 :'+DripItem+'#'+DripItem.size());
            }
            if(DripItem.size()>0)
            {
                orderRecList.add(new Order(Type= 'TA_Placement',RecordTypeId=daOrder.RecordTypeId,Converted_from_Quote__c = true,General_Text__c=null,Quoteid=daQuote.Id,
                                           Status= 'Draft',Equipment_Type__c = 'DRIP',AccountId = daQuote.AccountId,EffectiveDate= System.today(),Pricebook2Id = daQuote.Pricebook2Id));
                System.debug('orderRecList 66 :'+orderRecList+'#'+orderRecList.size());
            }
        }
        //Add to Espresso OrderLineItem
        if(espreItemQutote.size()>0)
        {
            System.debug('espreItemQutote 72 :'+espreItemQutote+'#'+espreItemQutote.size());
            for(QuoteLineItem espre:espreItemQutote)
            {
                EspreItem.add(new OrderItem(PriceBookEntryId = espre.PriceBookEntryId,Usage__c=espre.Ownership_Status__c,UnitPrice=espre.UnitPrice,
                                            Quantity=espre.Quantity,Comped__c=false));
                System.debug('EspreItem 77 :'+EspreItem+'#'+EspreItem.size());
            }
            if(EspreItem.size()>0)
            {
                orderRecList.add(new Order(Type= 'TA_Placement',RecordTypeId=daOrder.RecordTypeId,Converted_from_Quote__c = true,General_Text__c=null,Quoteid=daQuote.Id,
                                           Status= 'Draft',Equipment_Type__c = 'Espresso',AccountId = daQuote.AccountId,EffectiveDate= System.today(),Pricebook2Id = daQuote.Pricebook2Id));
                System.debug('orderRecList 83 :'+orderRecList+'#'+orderRecList.size());
            }
        }
        //Add to Specialty OrderLineItem
        if(specItemQutote.size()>0)
        {
            System.debug('specItemQutote 89 :'+specItemQutote+'#'+specItemQutote.size());
            for(QuoteLineItem spec:specItemQutote)
            {
                SpecItem.add(new OrderItem(PriceBookEntryId = spec.PriceBookEntryId,Usage__c=spec.Ownership_Status__c,UnitPrice=spec.UnitPrice,
                                           Quantity=spec.Quantity,Comped__c=false));
                System.debug('SpecItem 94 :'+SpecItem+'#'+SpecItem.size());
            }
            if(SpecItem.size()>0)
            {
                orderRecList.add(new Order(Type= 'TA_Placement',RecordTypeId=daOrder.RecordTypeId,Converted_from_Quote__c = true,General_Text__c=null,Quoteid=daQuote.Id,
                                           Status= 'Draft',Equipment_Type__c = 'Specialty',AccountId = daQuote.AccountId,EffectiveDate= System.today(),Pricebook2Id = daQuote.Pricebook2Id));
                System.debug('orderRecList 83 :'+orderRecList+'#'+orderRecList.size());
            }
        }
        //Add condition for NA here
        
        //Insert OrderRecList
        Insert orderRecList;
        System.debug('orderRecList after Insert 107 :'+orderRecList+'#'+orderRecList.size());
        System.debug('orderRecList :: '+orderRecList.Size());
        for(Order loopOrd: orderRecList){            
            if(loopOrd.Equipment_Type__c=='DRIP'){
                
                for(OrderItem loopDripItem : DripItem){                    
                    loopDripItem.OrderId = loopOrd.id;  
                    loopDripItem.BypassFieldValidation__c = TRUE; // Added for MAT Bug NCPSL-16652                  
                    ListOfOrderItem.add(loopDripItem);
                    
                }
            }
            else if(loopOrd.Equipment_Type__c=='Espresso'){                
                for(OrderItem loopEspreItem : EspreItem){                    
                    loopEspreItem.OrderId = loopOrd.id;   
                    loopEspreItem.BypassFieldValidation__c = TRUE;// Added for MAT Bug NCPSL-16652                 
                    ListOfOrderItem.add(loopEspreItem);                    
                }
                
            }
            else if(loopOrd.Equipment_Type__c=='Specialty'){                
                for(OrderItem loopSprecItem : SpecItem){                    
                    loopSprecItem.OrderId = loopOrd.id;
                    loopSprecItem.BypassFieldValidation__c = TRUE;// Added for MAT Bug NCPSL-16652                    
                    ListOfOrderItem.add(loopSprecItem);                    
                }
                
            }
        }
        Insert ListOfOrderItem;        
        System.debug('ListOfOrderItem:: '+ListOfOrderItem); 
    }
    
    //*********Prepare Order*********************
    //
    private static void prepareOrder(Map<string,List<QuoteLineItem>> mapSingleEuipType,Map<string,List<QuoteLineItem>> mapMultiEuipType,List<QuoteLineItem> blankEquipmentType,
                                     Order daOrder,List<String>inactivePbes,Quote daQuote)
    {
        System.debug('mapSingleEuipType Multiple:: '+mapSingleEuipType+'#'+mapSingleEuipType.size()); 
        System.debug('mapMultiEuipType  Multiple:: '+mapMultiEuipType+'#'+mapMultiEuipType.size());
        System.debug('blankEquipmentType  Multiple:: '+blankEquipmentType+'#'+blankEquipmentType.size()); 
        System.debug('daOrder  Multiple:: '+daOrder); 
        System.debug('daQuote Multiple:: '+daQuote); 
        
        //Handle where multi and single equipment type exists
        if(mapMultiEuipType!=null && mapMultiEuipType.size()>0 && mapSingleEuipType!=null && mapSingleEuipType.size()>0)
        {
            
            
            if(mapMultiEuipType.size()>1)
            {
                System.debug('MultiEquip size greater than 1');
                Map<string,List<QuoteLineItem>> mapMultiTypeCommon=handleMultipleEquipType(mapMultiEuipType);
                System.debug('mapMultiTypeCommon :'+mapMultiTypeCommon+'#'+mapMultiTypeCommon.size());
                for(string strMutiKey:mapMultiTypeCommon.keySet())
                {
                    if(mapSingleEuipType.containsKey(strMutiKey))
                    {
                        mapSingleEuipType.get(strMutiKey).addAll(mapMultiTypeCommon.get(strMutiKey));
                    }
                    else{
                        mapSingleEuipType.put(strMutiKey,mapMultiTypeCommon.get(strMutiKey));
                    }
                }
                
            }
            else{
                System.debug('MultiEquip ==1');
                List<string> splitted=new List<string>();
                string matchFound;
                for(string strMutiKey:mapMultiEuipType.keySet())
                {
                    splitted=strMutiKey.split(';');
                }
                for(string alone:splitted)
                {
                    if(mapSingleEuipType.containsKey(alone))
                    {
                        matchFound=alone;
                        break;
                    }
                }
                if(!String.isBlank(matchFound))
                {
                    List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                    for (List<QuoteLineItem> collection : mapMultiEuipType.values())
                        lstitemsFlat.addAll(collection);
                    mapSingleEuipType.get(matchFound).addAll(lstitemsFlat);
                }
                else{
                    for(string strMutiKey:mapMultiEuipType.keySet())
                    {
                        for(string strgetEqui:strMutiKey.split(';'))
                        {
                            mapSingleEuipType.put(strgetEqui,mapMultiEuipType.get(strMutiKey));
                            break;
                        }
                        break;
                    }
                }
                
            }
            
        }
        //Handle where only multiple equipment type exists
        if(mapMultiEuipType!=null && mapMultiEuipType.size()>0 && mapSingleEuipType!=null && mapSingleEuipType.size()==0)
        {
            //More than one multiple equipment type exists
            if(mapMultiEuipType.size()>1){
                mapSingleEuipType=handleMultipleEquipType(mapMultiEuipType);
            }
            
            //Only one multiple equipment type exists
            
            //Existing Starts here
            if(mapMultiEuipType.size()==1){
                System.debug('At Line 183');
                for(string strEquipMulti:mapMultiEuipType.KeySet()){
                    System.debug('strEquipMulti:: '+strEquipMulti);
                    for(string strfetchSingle:strEquipMulti.split(';'))
                    {
                        System.debug('strfetchSingle ::'+strfetchSingle);
                        if(!mapSingleEuipType.containsKey(strfetchSingle))
                        {
                            System.debug('At Line 192');
                            List<QuoteLineItem> multiLines=mapMultiEuipType.get(strEquipMulti);
                            mapSingleEuipType.put(strfetchSingle,multiLines);
                            System.debug('mapSingleEuipType 9194: '+mapSingleEuipType+'#'+mapSingleEuipType.size()); 
                            break;
                        }
                        
                    }
                    
                }
            }
            //Existing ends here
            
        }
        //Call create Order
        createOrder(mapSingleEuipType,blankEquipmentType,daOrder,inactivePbes,daQuote);
    }
    
    //-----FindEquipmentType*****************************
    //
    public static string findEquipmentType(Quote daQuote,Order daOrder,List<String>inactivePbes)
    {
        //Declare variable to hold single/multiple equipment type	
        List<QuoteLineItem> blankEquipmentType=new List<QuoteLineItem>();
        Map<string,List<QuoteLineItem>> mapSingleEuipType=new Map<string,List<QuoteLineItem>>() ;
        Map<string,List<QuoteLineItem>> mapMultiEuipType=new Map<string,List<QuoteLineItem>>() ;
        //loop over QuoteLineItem and insert values to map based on single/multiple equipment type
        
        //Handle multiple line items
        for(QuoteLineItem qliObj:daQuote.QuoteLineItems){
            if(qliObj.PricebookEntry.IsActive){
                
                List<String> lstEquipDetermine=	qliObj.Equipment_Type__c==null?''.split(';'):qliObj.Equipment_Type__c.split(';');
                if(!lstEquipDetermine.isEmpty())
                {
                    //Check whether equipment type is single
                    if(lstEquipDetermine.size()==1)
                    {
                        if(!string.isBlank(lstEquipDetermine[0]))
                        {
                            if(!mapSingleEuipType.containsKey(lstEquipDetermine[0]))
                            {
                                mapSingleEuipType.put(lstEquipDetermine[0],new List<QuoteLineItem>{qliObj});
                            }
                            else{
                                mapSingleEuipType.get(lstEquipDetermine[0]).add(qliObj);
                            }
                            
                        }
                        //If single equipment type with blank values add to List
                        else{
                            blankEquipmentType.add(qliObj);
                            System.debug('blankEquipmentType ::'+'#'+blankEquipmentType.size()+'#'+blankEquipmentType);
                        }
                    }
                    else{
                        if(!mapMultiEuipType.containsKey(qliObj.Equipment_Type__c))
                        {
                            mapMultiEuipType.put(qliObj.Equipment_Type__c,new List<QuoteLineItem>{qliObj});
                            
                        }
                        else{
                            mapMultiEuipType.get(qliObj.Equipment_Type__c).add(qliObj);
                        }                  
                        
                    }
                }
                
            }
        }
        //call prepareOrder
        if( (mapSingleEuipType.get('NA')!=null && daQuote.QuoteLineItems.size()==mapSingleEuipType.get('NA').size()) || daQuote.QuoteLineItems.size()==0  )
        {
            return daQuote.Id+'_NoOrder';
        }
        else{
            prepareOrder(mapSingleEuipType,mapMultiEuipType,blankEquipmentType,daOrder,inactivePbes,daQuote);
            return daQuote.Id;
        }
        
    }
    
    private static Map<string,List<QuoteLineItem>> handleMultipleEquipType(Map<string,List<QuoteLineItem>> mapMultiEuipType)
    {
        Map<string,List<QuoteLineItem>> mapUniqueEuipType=new Map<string,List<QuoteLineItem>>();
        
        Set<string> uniqueEquipType=new Set<string>();
        integer dripCount=0;
        integer espCount=0;
        integer speCount=0;
        List<QuoteLineItem> lstDripCreate=new List<QuoteLineItem>();
        List<QuoteLineItem> lstEspCreate=new List<QuoteLineItem>();
         List<QuoteLineItem> lstSpeCreate=new List<QuoteLineItem>();
        
        system.debug('mapMultiEuipType : handleMultipleEquipType '+mapMultiEuipType);
        for(string strEquipMulti:mapMultiEuipType.KeySet())
        {
            for(string strItr:strEquipMulti.split(';'))
            {
                if(!uniqueEquipType.contains(strItr))
                {
                    uniqueEquipType.add(strItr);
                }
            }			
            
        }
        if(uniqueEquipType.size()>0)
        {
            system.debug('uniqueEquipType list :'+uniqueEquipType);
            for(string uniqueTypeSet:uniqueEquipType)
            {
                system.debug('uniqueEquipType 334 :'+uniqueTypeSet);
                for(string strEquipMulti:mapMultiEuipType.KeySet())
                {
                    system.debug('strEquipMulti 336 :'+strEquipMulti);
                    if(strEquipMulti.contains(uniqueTypeSet))
                    {
                        system.debug('strEquipMulti contains Drip');
                        if(uniqueTypeSet.equalsIgnoreCase('DRIP'))
                        {
                            system.debug('In Drip');
                            dripCount++;
                            lstDripCreate.addAll(mapMultiEuipType.get(strEquipMulti));
                           
                        }
                       else if(uniqueTypeSet.equalsIgnoreCase('Espresso'))
                        {
                            system.debug('In Espresso');
                            System.debug('lstDripCreate1:'+lstDripCreate);           				 
            				System.debug('lstDripCreate1:'+lstDripCreate.size());
                            espCount++;
                            lstEspCreate.addAll(mapMultiEuipType.get(strEquipMulti));
                            
                        }
                        if(uniqueTypeSet.equalsIgnoreCase('Specialty'))
                        {
                            system.debug('In Specialty');
                            system.debug('uniqueTypeSet :'+uniqueTypeSet);
                            speCount++;
                            lstSpeCreate.addAll(mapMultiEuipType.get(strEquipMulti));
                            
                        }
                    }
                }
                
            }
            System.debug('lstDripCreate:'+lstDripCreate);
            System.debug('lstDripCreate:'+lstDripCreate.size());            
            System.debug('lstEspCreate:'+lstEspCreate );           
            System.debug('lstEspCreate:'+lstEspCreate.size());       
            System.debug('lstSpeCreate:'+lstSpeCreate);            
            System.debug('lstSpeCreate:'+lstSpeCreate.size());
        }
        System.debug('Drip Escp spe :'+dripCount+'#'+espCount+'#'+speCount);
        //++++
        if((dripCount<mapMultiEuipType.size()) && (espCount<mapMultiEuipType.size()) && (speCount<mapMultiEuipType.size()))
        {
            system.debug('At line 397');
            List<Integer> sortedList=new List<Integer>();
            Set<id> setIds=new Set<Id>();
            sortedList.add(dripCount);
            sortedList.add(espCount);
            sortedList.add(speCount);
            sortedList.sort();
            
            if(sortedList[2]==dripCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();                
                    for(QuoteLineItem objQu:lstDripCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('DRIP',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[2]==espCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
               
                    for(QuoteLineItem objQu:lstEspCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Espresso',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[2]==speCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstSpeCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Specialty',lstitemsFlat);
                        }
                    }
                
            }
            
            
            if(sortedList[1]==dripCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
               
                    for(QuoteLineItem objQu:lstDripCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('DRIP',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[1]==espCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstEspCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Espresso',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[1]==speCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstSpeCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Specialty',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[0]==dripCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstDripCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('DRIP',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[0]==espCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstEspCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Espresso',lstitemsFlat);
                        }
                    }
                
            }
            
            if(sortedList[0]==speCount)
            {
                List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
                
                    for(QuoteLineItem objQu:lstSpeCreate)
                    {
                        if(!setIds.contains(objQu.Id))
                        {
                            lstitemsFlat.add(objQu);
                            setIds.add(objQu.Id);
                            mapUniqueEuipType.put('Specialty',lstitemsFlat);
                        }
                    }
                
            }
        }
        
        
        //++++
        //--------------------
        if(dripCount==mapMultiEuipType.size())
        {
            List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
            for (List<QuoteLineItem> collection : mapMultiEuipType.values())
                lstitemsFlat.addAll(collection);
            mapUniqueEuipType.put('DRIP',lstitemsFlat);
        }
        // 
        if(espCount==mapMultiEuipType.size())
        {
            List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
            for (List<QuoteLineItem> collection : mapMultiEuipType.values())
                lstitemsFlat.addAll(collection);
            mapUniqueEuipType.put('Espresso',lstitemsFlat);
            
        }
        
        if(speCount==mapMultiEuipType.size())
        {
            List<QuoteLineItem> lstitemsFlat=new List<QuoteLineItem>();
            for (List<QuoteLineItem> collection : mapMultiEuipType.values())
                lstitemsFlat.addAll(collection);
            mapUniqueEuipType.put('Specialty',lstitemsFlat);
            
        }
        //-------------------------
        return mapUniqueEuipType;	
        
    }
    
    
}