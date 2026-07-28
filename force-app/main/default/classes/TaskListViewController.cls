public with sharing class TaskListViewController {

     /**This is the list which will be passed to Visualforce Page**/
    public List<Task> selectedTaskList { get; set; }
    public Boolean isNoRecords { get; set; }
    
    public TaskListViewController(ApexPages.StandardSetController listcontroller) {
        Set < Id > taskSelectedIds = new set < Id > ();
        selectedTaskList = new List <task>();
        isNoRecords = false;
            
        for (Task c: (Task[]) listcontroller.getSelected()) {
            taskSelectedIds.add(c.id);
        }
       if(taskSelectedIds.isEmpty())
            isNoRecords = true;
        else
        /**Querying on the Selected records and fetching fields **/
         selectedTaskList = [SELECT Id,OwnerId,Status from task WHERE Id in: taskSelectedIds];
           
    }
}