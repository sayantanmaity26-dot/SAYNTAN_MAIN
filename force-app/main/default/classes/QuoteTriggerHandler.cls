public without sharing class QuoteTriggerHandler {
  public static void triggerHandler() 
  { 
    if (Trigger.isBefore & Trigger.isDelete ) 
    {
          QuoteServices.deleteDraftQuote(trigger.old);
    }else if(Trigger.IsAfter & Trigger.IsUpdate){
          QuoteServices.createTAChecklist((List<Quote>)Trigger.new,(Map<Id, Quote>)Trigger.oldMap);
    }
  }   
}