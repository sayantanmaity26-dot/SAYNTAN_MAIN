global class UpdateEmailsAfterRefresh implements Database.Batchable<sObject>
{  
    global final String query;
    global final String SPECIAL_CHAR_PATTERN = '[^\\w\\*]';

    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        return Database.getQueryLocator('SELECT Id, Email FROM Contact WHERE Email != NULL');
    }

    global void execute(Database.BatchableContext BC, List<SObject> scope)
    {
        List <Contact> lstContacts = new list<Contact>();

        String orgAbbreviation = '.' + UserInfo.getUserName().substringAfterLast('.');
        String sandboxName = UserInfo.getUserName().substringAfterLast('.');
		
        //run only in sandbox
        if (runningInASandbox()){
        	for(Sobject s : scope){
            	Contact a = (Contact) s;
            	if(a.Email != NULL && !checkSpecialCharacter(a.Email)){
                	if(a.Email.substringAfterLast('.') != sandboxName){
                    	a.Email = a.Email + orgAbbreviation;
                	}
                	lstContacts.add(a);
            	}
        	}
        	Update lstContacts;
        }
    }    

    global Boolean checkSpecialCharacter(String email){
        Boolean isSpecial = false;
        Pattern p = Pattern.compile(SPECIAL_CHAR_PATTERN);
        Matcher pm = p.matcher(email);
        while (pm.find()) {
            if(pm.group(0) != '.' && pm.group(0)!= '@'){
                isSpecial = true;   
            }
        }

        return isSpecial;
    }
    
    global Boolean runningInASandbox(){
    	Boolean runningInASandbox = false;
        runningInASandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        return runningInASandbox;
    }

    global void finish(Database.BatchableContext BC){}
}
