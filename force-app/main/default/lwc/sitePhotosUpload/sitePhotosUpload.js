import { LightningElement, api, wire } from 'lwc'; 
import uploadFilesBatch from '@salesforce/apex/FileUploadController.uploadFilesBatch';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getVenueImageNames from '@salesforce/apex/FileUploadController.getVenueImageNames';
import { CloseActionScreenEvent } from 'lightning/actions';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';

// created sitePhotosUpload as part of NCPSL-23719
export default class sitePhotosUpload extends NavigationMixin(LightningElement)  {
    isSaving = false;
    


    frontFile;
    installFile;
    executionFile;
    
    frontFileContentVersionId; 
    installFileContentVersionId;
    executionFileContentVersionId;
    
    frontFileName = null;
    installFileName = null;
    executionFileName = null;
    _recordId;
    image1Name;
    image2Name;
    image3Name;
    replacedFrontImage=false;
    replacedInstallImage=false;
    replacedexecutionImage=false;
    
    @wire(CurrentPageReference) pageRef;

    @api
    get recordId() {
        return this._recordId;
    }
    
    set recordId(value) {
        this._recordId = value;
        if (this._recordId) {
            this.fetchImageNames(this._recordId);
        }
    }
    
    fetchImageNames(venueId) {
        getVenueImageNames({recordId: this._recordId})
            .then(result => {
                this.image1Name = result.image1 || null;
                this.image2Name = result.image2 || null;
                this.image3Name = result.image3 || null;
            })
            .catch(error => {
                console.error('Error fetching image names:', error);
            });
    }
    
    handleFrontFile(event) {
        const uploadedFiles = event.detail.files;
        console.log('uploadedFiles',uploadedFiles);
        if (uploadedFiles.length > 0) {
            this.frontFile = uploadedFiles[0];
            //Added SBUX - Compliance as part of NCPSL - 24511
            this.frontFileName = 'SBUX Compliance '+this.frontFile.name;
            this.frontFileContentVersionId = this.frontFile.documentId; 
            
            if (this.image1Name !== null) {
                this.replacedFrontImage = true;
            }
        }
    }
    
    handleInstallFile(event) {
        const uploadedFiles = event.detail.files;
        if (uploadedFiles.length > 0) {
            this.installFile = uploadedFiles[0];
            //Added SBUX - Compliance as part of NCPSL - 24511
            this.installFileName = 'SBUX Compliance '+ this.installFile?.name;
            this.installFileContentVersionId = this.installFile.documentId; 
            
            if(this.image2Name!==null){
                this.replacedInstallImage=true;
            }
        }  
    }
    
    handleExecutionFile(event) {
        const uploadedFiles = event.detail.files;
        if (uploadedFiles.length > 0) {
            this.executionFile = uploadedFiles[0];
            //Added SBUX - Compliance as part of NCPSL - 24511
            this.executionFileName = 'SBUX Compliance '+this.executionFile?.name;
            this.executionFileContentVersionId = this.executionFile.documentId;
            
            if(this.image3Name!==null){
                this.replacedexecutionImage=true;
            }
        }
    }
    
   async handleSave() {
        const uploads = [];
        
        if (this.frontFileContentVersionId) {
            uploads.push({
                fileName: this.frontFile.name,
                documentId: this.frontFileContentVersionId, // Sending ContentVersion ID to Apex
                imageStatus: this.replacedFrontImage,
                attachmentType: 'Exterior Front of Location'
            });
        }
        if (this.installFileContentVersionId) {
            uploads.push({
                fileName: this.installFile.name,
                documentId: this.installFileContentVersionId, // Sending ContentVersion ID to Apex
                imageStatus: this.replacedInstallImage,
                attachmentType: 'Approach to the Location'
            });
        }
        if (this.executionFileContentVersionId) {
            uploads.push({
                fileName: this.executionFile.name,
                documentId: this.executionFileContentVersionId, // Sending ContentVersion ID to Apex
                imageStatus: this.replacedexecutionImage,
                attachmentType: 'Actual Functioning Execution of the Location'
            });
        }

        if (uploads.length === 0) {
            this.showToast('Warning', 'No new files selected for upload.', 'warning');
            return;
        }

        this.isSaving = true;

        try {
            await uploadFilesBatch({
                recordId: this._recordId,
                fileWrappersJson: JSON.stringify(uploads) 
            });

            this.showToast('Success', 'image(s) uploaded successfully.', 'success');
            this.dispatchEvent(new CloseActionScreenEvent());
            
            setTimeout(()=>{
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        'recordId': this._recordId,
                        'objectApiName': 'Venue__c',
                        'actionName': 'view',
                    },
                });
                this.dispatchEvent( new CustomEvent('refresh') );
            }, 300);
        } catch (error) {
            this.showToast('Error', error.body?.message || error.message, 'error');
        } finally {
            this.isSaving = false;
        }
    }
    
    
    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    
    get getacceptedFormats() {
        return '.jpg, .jpeg, .png, .gif, .TIFF, .heif, .heic';
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}