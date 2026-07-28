global class BatchScheduleDeactivateUser implements Schedulable
{
    global void execute(System.SchedulableContext sc)
    {
        // Implement any logic to be scheduled
        
        // We now call the batch class to be scheduled
        BatchClassForDeactivateUser b = new BatchClassForDeactivateUser();
        //Parameters of ExecuteBatch(context,BatchSize)        
        database.executebatch(b,100);
        
    } 
    
}