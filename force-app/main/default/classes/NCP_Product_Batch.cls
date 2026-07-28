/* Batch job to Upsert PricebookEntry  Records for Baskets called via Product2Services Class.
 * @Author          Vinod Puvvada (Accenture)
 * @Date Created    14th March,2020
 * Last Modified    24th July,2020
 * Requirement 		NCPSL-5839, MVP+ Sprint 2
 * Description      This batch class will add all the newly upserted Baskets to Pricebooks based on the Material Type FG/TA
 */
global without sharing class NCP_Product_Batch implements Database.Batchable<sObject>, Database.Stateful {

    global final set<Id> baskIds;
    private Integer successes;
    private String query;
    private Boolean FGPricebookCheck;
    private Boolean TAPricebookCheck;
    private final String pbeLabel;

 
    
    /** Default constructor
     *  @name   NCP_Product_Batch
	 *  @param  baskIds    Set of Id with basket Record IDs used by 'NCP_Product_Batch'
     */
    global NCP_Product_Batch(set<Id> baskIds)
    {
        this.successes 			= 0;
        this.baskIds   			= baskIds;
        this.pbeLabel 			= Schema.PricebookEntry.SObjectType.getDescribe().getLabel();
        this.query 	   			= '';
        this.FGPricebookCheck 	= false;
        this.TAPricebookCheck 	= false;
    }
 
    /** Batch initialization
     *  @name   start
     *  @param  BC  Database.BatchableContext of batch job
     *  @return Database.QueryLocator with scope
     */
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        if(!Test.isRunningTest())
        {
            query='select id,Account_DistributionChannel_ExtID__c from PriceBook2 where isStandard != True AND Account_DistributionChannel_ExtID__c != NULL';
        }else
        {
            query='select id,Account_DistributionChannel_ExtID__c from PriceBook2 WHERE Account_DistributionChannel_ExtID__c != NULL';
        }
       return Database.getQueryLocator(query);
    }
 
    /** Batch execution
     *  @name   execute
     *  @param  BC      Database.BatchableContext of batch job
     *  @param  scope   List<PriceBook2> with records to upsert the respective Basket PricebookEntries
     */
    global void execute(Database.BatchableContext BC, List<PriceBook2> scope)	
    {
        List<Database.UpsertResult> urList; 
        List<PriceBookEntry> priceBooksToUpsert = new List<PriceBookEntry>();
        List<Product2> newlyUpserted = [SELECT id,SAP_Ext_Id__c,Material_Type__c FROM Product2 WHERE isActive=TRUE AND Basket__c =TRUE AND Material_Type__c != NULL AND SAP_Ext_Id__c != NULL AND ID in:baskIds ];
        
        // ALigning the Pricebook Id with its Pricebook Entries in a Map
        priceBooksToUpsert = PriceBookServices.upsertPricebookEntries(scope, newlyUpserted);
        
        
        
        
        /* Upsert all the Pricebooks based on the priceBooksToUpsert list w.r.t Account_DisChan_Product2_ExtID__c */
        if(priceBooksToUpsert.size()>0 || !priceBooksToUpsert.isEmpty())
        {
            urList=	Database.upsert(priceBooksToUpsert, PriceBookEntry.fields.Account_DisChan_Product2_ExtID__c,false);
        	
            for ( Database.UpsertResult ur : urList ) 
            {
                if ( ur.isSuccess() ) {
                    /* increment success count for tracking */
                    ++this.successes;
                } 
            }
        }
        
}
 
    /** Batch finalization
     *  @name   finish
     *  @param  BC  Database.BatchableContext of batch job
     */
    global void finish(Database.BatchableContext BC)
    {
        System.debug( '--> NCP_Product_Batch.finish() .. successfully Upserted ' +
                this.successes + ' ' + pbeLabel + ' records' );
        
    }
 }
