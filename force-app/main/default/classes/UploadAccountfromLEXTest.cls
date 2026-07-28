@isTest
public class UploadAccountfromLEXTest {
    @isTest
    static void uploadacc(){
        
        List<Account> LstAcc =  NCP_testUtilityClasses.createAccounts();
        System.debug('LstAcc :' + LstAcc);
        String accSAPId = '[{"CustomerSAPID":"'+LstAcc[0].SAP_Ext_ID__c+'","PONumber":"PONumber1"},{"CustomerSAPID":"'+
            				LstAcc[1].SAP_Ext_ID__c+'","PONumber":"PONumber2"},{"CustomerSAPID":"'+LstAcc[2].SAP_Ext_ID__c+
            			'","PONumber":"PONumber3"},{"CustomerSAPID":"567832","PONumber":"PONumber4"},{"CustomerSAPID":"567989","PONumber":"PONumber5"},{"CustomerSAPID":"9856473","PONumber":"PONumber6"}]';
        System.debug('accSAPId :' + accSAPId);
        Test.startTest();
        UploadAccountfromLEX accList= UploadAccountfromLEX.insertData(accSAPId);
        List<Object> accounts= new List<Object>();
        accounts.add(accList);
        System.assertEquals(1, accounts.Size());
        Test.stopTest();        
        
    }
    
    @isTest
    static void uploadProd(){
        
        List<Product2> prd_s = new List<Product2>();
        Product2 p=new Product2(Name='Test Product', Description='Test Product 1', productCode='ABC',SAP_Ext_Id__c='B123456788',isActive=true,StockKeepingUnit='B123456788',Basket__c = false);
        Product2 p2=new Product2(Name='Test Product2', Description='Test Product 2', productCode='ABCd',SAP_Ext_Id__c='B123456789',isActive=true,StockKeepingUnit='B123456789',Basket__c = false);
        prd_s.add(p);
        prd_s.add(p2);
        if(prd_s.size()>0)
        {
            insert prd_s;
            
            String ProdWithQuan = '[{"Product SKU":"'+prd_s[0].StockKeepingUnit+'","Quantity":"4"},{"Product SKU":"'+prd_s[1].StockKeepingUnit+'","Quantity":"5"},{"Product SKU":"B123456787","Quantity":"5"}]';
            System.debug('ProdWithQuan :' + ProdWithQuan);
            Test.startTest();
            UploadAndValidateProductfromLEX prodlist= UploadAndValidateProductfromLEX.insertData(ProdWithQuan);
            List<Object> prods= new List<Object>();
            prods.add(prodlist);
            //System.assertEquals();
            Test.stopTest();        
        }
	}
}