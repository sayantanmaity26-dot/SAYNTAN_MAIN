public with sharing class SelectedBrandDisChannelCalculator {
    /**
    *    @author :  Cognizant Technology solutions  
    *    @description : Created this class to get Pass the dist channel value to the flow for EDR Process as part of NCPSL-23451
    * @lastmodified : 06/19/2025
    */
    // Wrapper class to return data to Flow
    public class BrandChannelWrapper {
        @InvocableVariable
        public String accountId;
 
        @InvocableVariable
        public String distChannel;
 
        @InvocableVariable
        public String brands;
    }
 
    // Invocable method to calculate distribution channel based on selected brands
    @InvocableMethod
    public static List<BrandChannelWrapper> GetCalculatedDistChannel(List<Account> accList) {
        List<String> Dist_Chan08 = new List<String>(Label.DistChannel_08.split(','));
        List<String> Dist_Chan09 = new List<String>(Label.DistChannel_09.split(','));
        List<String> Dist_Chan10 = new List<String>(Label.DistChannel_10.split(','));
        List<String> Dist_Chan13 = new List<String>(Label.DistChannel_13.split(','));
 
        List<BrandChannelWrapper> results = new List<BrandChannelWrapper>();
 
        for (Account acc : accList) {
            BrandChannelWrapper wrapper = new BrandChannelWrapper();
            wrapper.accountId = acc.Id;
            wrapper.brands = acc.Brands__c;
 
            if (acc.Brands__c != null) {
                List<String> selectedBrand = acc.Brands__c.split(';');
                Set<String> uniqueSelectedBrand = new Set<String>();
                uniqueSelectedBrand.add('06 - Default'); // Default channel
 
                for (String brand : selectedBrand) {
                    if (Dist_Chan08.contains(brand)) uniqueSelectedBrand.add('08 - Ambient');
                    if (Dist_Chan09.contains(brand)) uniqueSelectedBrand.add('09 - Chilled');
                    if (Dist_Chan10.contains(brand)) uniqueSelectedBrand.add('10 - Frozen');
                    if (Dist_Chan13.contains(brand)) uniqueSelectedBrand.add('13 - Trade Asset');
                }
 
                wrapper.distChannel = String.join(new List<String>(uniqueSelectedBrand), '; ');
            } else {
                wrapper.distChannel = null;
            }
 
            results.add(wrapper);
        }
 
        return results;
    }
}