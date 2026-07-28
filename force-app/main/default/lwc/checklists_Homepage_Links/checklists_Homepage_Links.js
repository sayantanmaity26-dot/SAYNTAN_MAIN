import { LightningElement } from 'lwc';
import NPS_Salesforce_Admin_Email from '@salesforce/label/c.NPS_Salesforce_Admin_Email';
import hasPermission from '@salesforce/customPermission/dotPortalLinkToSpecificProfile';

export default class Checklists_Homepage_Links extends LightningElement {
        label = {
            NPS_Salesforce_Admin_Email
        };
    // Added as part of NCPSL-24601 2nd march 2026
    get showLink() {
         return hasPermission; 
        }
         // true if user has permission 
}