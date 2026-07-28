/**
* Class Name: GenesysCTIExtensions
* Created By:Cognizant
* Requirement/Project Name:Release 7.1 Sprint 3: NCPSL-20848
* Description:Created to customize the screen pop for Genesys integration to display customer phone number on contact layout
*/
global class GenesysCTIExtensions implements  purecloud.CTIExtension.ScreenPop {
    
    public String onScreenPop(String data) {
        system.debug('data-->'+data);
        Map<String, Object> dataToReturn = new Map<String, Object>();
        try{
            Map<String, Object> screenPopData = (Map<String, Object>) JSON.deserializeUntyped(data);  
            return GenesysCTIExtensionsHandler.handleScreenPop(screenPopData);
        } catch(Exception e){
            HandleCustomException.logException( e, 'Internal Exception', 'Genesys System', 'Internal');
        }
        return  JSON.serialize(dataToReturn.put('defaultScreenPop', true ));
    }
}