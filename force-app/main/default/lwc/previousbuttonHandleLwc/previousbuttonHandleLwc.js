import { LightningElement,api } from 'lwc';
import {FlowNavigationBackEvent,FlowNavigationNextEvent} from 'lightning/flowSupport';

export default class PreviousbuttonHandleLwc  extends LightningElement {
  @api availableActions = [];
  @api BackClick;
  @api nextbuttonName;

  @api 
  get nextbutton(){
    if(this.nextbuttonName!=null){
      return this.nextbuttonName;
    }else{
      return "Next";
    }
  }

  handleNext() {
    if (this.availableActions.find((action) => action === "NEXT")) {
      const navigateNextEvent = new FlowNavigationNextEvent();
      this.dispatchEvent(navigateNextEvent);
    }
  }
  handleBack() {
    if (this.availableActions.find((action) => action === "BACK")) {
      if(this.BackClick == false){
        this.BackClick = true;
      }
      const navigateBackEvent = new FlowNavigationNextEvent();
      this.dispatchEvent(navigateBackEvent);
    }
  }
}