public class PSS_Account_Filter {

    /* This class is used to filter the account on the basis of the logic given by,	
        NCPSL-13937	
        NCPSL-14856	
        NCPSL-15838		
	*/
    @InvocableMethod(label='Account Filter')
    public static List<List<Account>> filterAcc(List<FlowInputsAccountFilter> inputs){
        
        List<List<Account>> accountLists = new List<List<Account>>();
        FlowInputsAccountFilter objInput = inputs.get( 0 );
        System.debug('objInput: ' +objInput);
        System.debug('objInput.Excluded_Banner::'+objInput.Excluded_Banner);
        List<String> sample = new List<String>();
        
        List<String> ExcludedBannerList = objInput.Excluded_Banner.split(';');
        
        List<String> ExcludedFSMList = objInput.Excluded_FSM.split(';');
        List<String> ExcludedSegmentList = objInput.Excluded_Segment.split(';');
        System.debug('ExcludedBannerList:: '+ExcludedBannerList);
        System.debug('ExcludedFSMList:: '+ExcludedFSMList);
        System.debug('ExcludedSegmentList:: '+ExcludedSegmentList);
        System.debug('QUERY -->> Select Id from Account where Auto_SBUX_Brew_Winter__c = true AND SBUX_Brew_Only_Portion_Pack_Size__c='
                     +objInput.portionSize+' AND Segment__c NOT IN '+ExcludedSegmentList+' AND Banner__c NOT IN '
                     +ExcludedBannerList+ ' AND FSM__c NOT IN '+ExcludedFSMList+' AND Account_Type__c=SAP Account AND NCP_Account_Status__c=Active AND Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null'
                    );
        //Integer portSize = Integer.valueOf(objInput.portionSize);
        List<Account> accObj = new List<Account>();
        if(objInput.PromoSeason.equalsIgnoreCase('Winter')){
            if(objInput.ProgType.equalsIgnoreCase('Brew Only')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Winter__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              SBUX_Brew_Only_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Winter__c = true AND  Auto_SBUX_Brew_Venues__c>0 AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Frappuccino')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Winter__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Winter__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }

            // ******************** Part of 4.2 Sprint 2 NCPSL - 16258 ******************** //
            //checks Espresso/Refreshers 
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Refreshers')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Refreshers_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Winter__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Refreshers_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Brew
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Brew')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Brew_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Winter__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Brew_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Foam
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Foam')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Foam_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Winter__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Foam_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ********************End of NCPSL - 16258 ******************** //
            //Checks for ProgramType Espresso
            else{
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Winter__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Winter__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
        }
        
        else if(objInput.PromoSeason.equalsIgnoreCase('Spring')){
            if(objInput.ProgType.equalsIgnoreCase('Brew Only')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Spring__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              SBUX_Brew_Only_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Spring__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Frappuccino')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Spring__c = true AND 
                              Auto_Frappuccino_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Spring__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** Part of 4.2 Sprint 2 NCPSL - 16258 ******************** //
            //checks Espresso/Refreshers
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Refreshers')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Refreshers_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Spring__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Refreshers_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Brew
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Brew')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Brew_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Spring__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Brew_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Foam
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Foam')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Foam_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Spring__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Foam_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** End of NCPSL - 16258 ******************** //
            //Checks for ProgramType Espresso
            else{
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Spring__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Spring__c = true AND 
                              Auto_SBUX_Espresso_Venues__c	>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
        }
        
        else if(objInput.PromoSeason.equalsIgnoreCase('Summer')){
            if(objInput.ProgType.equalsIgnoreCase('Brew Only')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Summer__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              SBUX_Brew_Only_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Summer__c = true AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND Auto_SBUX_Brew_Venues__c>0 AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Frappuccino')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Summer__c = true AND 
                              Auto_Frappuccino_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Summer__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** Part of 4.2 Sprint 2 NCPSL - 16258 ******************** //
            //checks Espresso/Refreshers
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Refreshers')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Refreshers_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Summer__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Refreshers_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Brew
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Brew')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Brew_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Summer__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Brew_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Foam
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Foam')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Foam_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Summer__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Foam_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** End of NCPSL - 16258 ******************** //
            //Checks for ProgramType Espresso
            else{
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Summer__c = true AND 
                              Auto_SBUX_Espresso_Venues__c	>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Summer__c = true AND 
                              Auto_SBUX_Espresso_Venues__c	>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
        }
        
        else if(objInput.PromoSeason.equalsIgnoreCase('Fall')){
            if(objInput.ProgType.equalsIgnoreCase('Brew Only')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Fall__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              SBUX_Brew_Only_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Fall__c = true AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND Auto_SBUX_Brew_Venues__c>0 AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Frappuccino')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Fall__c = true AND 
                              Auto_Frappuccino_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Fall__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** Part of 4.2 Sprint 2 NCPSL - 16258 ******************** //
            //checks Espresso/Refreshers
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Refreshers')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Refreshers_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Fall__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Refreshers_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Brew
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Brew')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Brew_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Fall__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Brew_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Foam
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Foam')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Foam_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Fall__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Foam_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
			// ******************** End of NCPSL - 16258 ******************** //
            //Checks for ProgramType Espresso
            else{
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Fall__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Fall__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
        }
        
        else if(objInput.PromoSeason.equalsIgnoreCase('Holiday')){
            if(objInput.ProgType.equalsIgnoreCase('Brew Only')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Holiday__c = true AND Auto_SBUX_Brew_Venues__c>0 AND 
                              SBUX_Brew_Only_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Brew_Holiday__c = true AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND Auto_SBUX_Brew_Venues__c>0 AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Frappuccino')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Holiday__c = true AND 
                              Auto_Frappuccino_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Autoship_Frapp_Active__c = true AND Auto_SBUX_Espresso_Holiday__c = true AND
                              Auto_Frappuccino_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** Part of 4.2 Sprint 2 NCPSL - 16258 ******************** //
            //checks Espresso/Refreshers
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Refreshers')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Refreshers_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Holiday__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Refreshers_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Brew
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Brew')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Brew_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Holiday__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Brew_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            //checks Espresso/Cold Foam
            else if(objInput.ProgType.equalsIgnoreCase('Espresso/Cold Foam')){
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Cold_Foam_Pre_scheduled_Active__c = true AND Auto_SBUX_Espresso_Holiday__c = true AND
                              SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND Cold_Foam_Pre_scheduled_Venues__c > 0 AND
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
            }
            
            // ******************** End of NCPSL - 16258 ******************** //
            //Checks for ProgramType Espresso
            else{
                if(objInput.portionSize!=null){
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Holiday__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND SBUX_Espresso_Portion_Pack_Size__c=:objInput.portionSize AND 
                              Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                else{
                    accObj = [Select Id from Account where Auto_SBUX_Espresso_Holiday__c = true AND 
                              Auto_SBUX_Espresso_Venues__c>0 AND Segment__c NOT IN :ExcludedSegmentList AND Banner__c NOT IN :ExcludedBannerList AND 
                              FSM__c NOT IN :ExcludedFSMList AND Account_Type__c='SAP Account' AND Account_Status__c='Active' AND Order_Block__c=false AND NCP_Account_Status__c ='Active' AND 
                              Autoship_SBUX_Active__c =true AND Pricebook_FinishedGoods__c!=null];
                }
                
            }
        }
        
        accountLists.add(accObj);
        System.debug('accountLists:: '+accountLists);
        return accountLists;
    }
    
    public class FlowInputsAccountFilter {
        
        @InvocableVariable
        public String Excluded_Banner;
        
        @InvocableVariable
        public String Excluded_FSM;
        
        @InvocableVariable
        public String Excluded_Segment;
        
        @InvocableVariable
        public String portionSize;
        
        @InvocableVariable
        public String PromoSeason;
        
        @InvocableVariable
        public String ProgType;
        
    }
}