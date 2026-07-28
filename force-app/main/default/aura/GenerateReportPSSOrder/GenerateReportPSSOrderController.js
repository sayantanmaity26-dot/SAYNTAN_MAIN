({
  doInit: function(component, event, helper) {
      helper.detailsOrder(component);
      //  helper.kitAccSum(component);
      
  },
  handleCancel: function(component, event, helper) {
    if (confirm('Are you sure you want to cancel?') == true){
    $A.get('e.force:refreshView').fire();
    }
     //Added for NCPSL-15689
},
  
  handleCreateOrder: function(component, event, helper) {
      var createOrder=component.get("v.orderDetailsPSS");
      //**********NCPSL-19896 Starts***********
      let button = event.getSource();
      button.set('v.disabled',true);
      //  *********** NCPSL-19896 ends************ 
      
      helper.createOrders(component,createOrder);
      //**********NCPSL-19896 Starts***********
      button.set('v.disabled',false);
      //  *********** NCPSL-19896 ends************
      //helper.kitAccSum(component);
      
  }, 
  // function automatic called by aura:waiting event  
  showSpinner: function(component, event, helper) {
      // remove slds-hide class from myLoadingSpinner
      var spinner = component.find("myLoadingSpinner");
      $A.util.removeClass(spinner, "slds-hide");
  },
  
  // function automatic called by aura:doneWaiting event 
  hideSpinner : function(component,event,helper){
      // add slds-hide class from myLoadingSpinner    
      var spinner = component.find("myLoadingSpinner");
      $A.util.addClass(spinner, "slds-hide");
  },
  
  downLoadReport : function(component,event,helper){
      console.log('Inside JS');
      var record = [];
      var hederName;
      var hederNameCount;
      var validData=component.get("v.orderDetailsPSS");
      var uniquePOvalue = validData[0].UniquePO;
      var orderdesc = component.get('v.orderDesc');    
      //Creating Header rows for Summary table
      hederName='Total Number of Customers';
      for ( var i = 0; i < validData.length; i++ ) {
          console.log('Inside summary data');
          
          for(var j=0;j<validData[i].kitCountTotal.length;j++)
          {      
              hederName=hederName+'#Total '+validData[i].kitCountTotal[j].kitName  ;                  
          };
          break;
      }
      record.push(hederName);
      //Creating Header rows for Summary table ends
      
      //Creating Header Count for Summary table
      hederNameCount=validData.length;
      for ( var i = 0; i < validData.length; i++ ) {
          console.log('Inside summary data');
          
          for(var j=0;j<validData[i].kitCountTotal.length;j++)
          {          
              console.log('Inside valid.kit data');
              hederNameCount=hederNameCount+'#'+validData[i].kitCountTotal[j].kitQuantity;
              
          }
          
          break;
      }
       record.push(hederNameCount);         
      
      for ( var i = 0; i < validData.length; i++ ) {
          console.log('Inside valid data');
          for(var j=0;j<validData[i].Kit.length;j++)
          {
              console.log('Inside valid.kit data');
              record.push({
                  SAPId:validData[i].SAPId,
                  AccName:validData[i].AccName,
                  // *********** NCPSL-18824 starts************ //
                  UniquePO:validData[i].UniquePO,
                  Orderdesc:orderdesc,
                  // *********** NCPSL-18824 Ends************ //
                  AccSegment:validData[i].AccSegment,
                  AccBanner:validData[i].AccBanner,
                  AccFSM:validData[i].AccFSM,
                  PromoSeason:validData[i].PromoSeason,
                  Year:validData[i].Year,
                  Shipdate:validData[i].Shipdate,
                  ShippingCharge:validData[i].ShippingCharge,
                  kitName:validData[i].Kit[j].kitName,
                  kitQuantity:validData[i].Kit[j].kitQuantity
              });
          }
          
      }
      
      //summary rec preparations ends here
      //console.log('record --> '+JSON.stringify(record));
    
      // call the helper function which "return" the CSV data as a String   
      var csv = helper.convertArrayOfObjectsToCSV(component,record);   
      if (csv == null){return;} 
      
      // ####--code for create a temp. <a> html tag [link tag] for download the CSV file--####     
      var hiddenElement = document.createElement('a');
      var poName = uniquePOvalue+' ' +'Validation';//component.get("v.poIdentifier");
      hiddenElement.href = 'data:application/vnd.ms-excel,' + encodeURIComponent(csv);
      hiddenElement.target = '_self'; // 
      hiddenElement.download = poName+'.csv';  // CSV file Name* you can change it.[only name not .csv] 
      document.body.appendChild(hiddenElement); // Required for FireFox browser
      hiddenElement.click(); // using click() js function to download csv file
  },
  
  
})