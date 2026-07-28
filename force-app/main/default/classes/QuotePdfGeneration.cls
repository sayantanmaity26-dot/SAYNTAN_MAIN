/**
* Class Name: QuotePdfGeneration
* Created By:Cognizant
* Requirement/Project Name:Release 3 Sprint 1: AZDO-1456502
* Description:Apex class purpose to send email.
*/
public without sharing class QuotePdfGeneration implements Queueable, Database.AllowsCallouts {
    public List<Id> quoteIds;
   public QuotePdfGeneration(List<Id> qIds){
        this.quoteIds = qIds;
    }
    public void execute(QueueableContext context) {   
        String quoteUrl = '/quote/quoteTemplateDataViewer.apexp?';
        //Get the Quote Template Id from Custom Settings
        String quoteTemplateId = Label.QuoteTemplateId;
        List<QuoteDocument> lstQuoteDoc = new List<QuoteDocument>();
        if(!quoteIds.isEmpty() && quoteIds.size() > 0) {
            for(Id quoteId :quoteIds) {
                //Construct the quote URL to generate PDF
                quoteUrl += 'id=' + quoteId;
                quoteUrl += '&headerHeight=156&footerHeight=40';
                quoteUrl += '&summlid=' + quoteTemplateId;
                //call the quote url
                PageReference pageRef = new PageReference(quoteUrl);
                //get the quotePdf
                Blob quoteBlob;
                if(Test.isRunningTest()) {
                    quoteBlob = Blob.valueOf('Generate Pdf'); 
                } else {
                    quoteBlob = pageRef.getContentAsPDF();
                }
                //initialze the QuoteDocument to hold the quote pdf for insertion
                QuoteDocument quoteDoc = new QuoteDocument();
                quoteDoc.Document = quoteBlob;
                quoteDoc.QuoteId = quoteId;
                lstQuoteDoc.add(quoteDoc);
                quoteUrl = '/quote/quoteTemplateDataViewer.apexp?';
            }
        }
        if(!lstQuoteDoc.isEmpty() && lstQuoteDoc.size() > 0){
            Database.insert(lstQuoteDoc);
        }
    }    
}