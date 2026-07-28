'use strict';
import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import setupManager from '@salesforce/apex/ManageAccountTeamCC.setupManager';
import deleteAtm from '@salesforce/apex/ManageAccountTeamCC.deleteAtm';
import insertAtm from '@salesforce/apex/ManageAccountTeamCC.insertAtm';
import updateAtm from '@salesforce/apex/ManageAccountTeamCC.updateAtm';

const columns = [
    { label: 'Name', fieldName: 'Name', type: 'text' },
    { label: 'Team Role', fieldName: 'TeamMemberRole', type: 'text' },
    { fixedWidth: 50, type: 'button-icon', typeAttributes: {alternativeText: 'Edit', iconName: 'utility:edit', name: 'edit', variant: 'bare'} },
    { fixedWidth: 50, type: 'button-icon', typeAttributes: {alternativeText: 'Delete', iconName: 'utility:delete', name: 'delete', variant: 'bare'} },
];

export default class ManageAccountTeamLwc extends NavigationMixin(LightningElement) {

    @api    acctId;                     // passed in from parent Aura wrapper
    @track  acctTeam        = [];
    @track  cols            = columns;
    @track  describedBy     = '';
    @track  errorMsg        = '';
    @track  hasError        = false;
    @track  isAddEdit       = false;
    @track  isDelete        = false;
    @track  managingMember  = null;
    @track  modalTitle      = '';
    @track  showModal       = false;
    @track  loading         = true;
    wiredManager;

    @wire( setupManager, { acctId: '$acctId' } )
    wireManager(value) {
        this.wiredManager = value;
        if ( value.data ) {
            if ( value.data.manageable ) {
                let tmpAcctTeam = [];
                value.data.acctTeam.forEach( member => {
                    tmpAcctTeam.push( {
                        Id              : member.Id,
                        Name            : member.User.Name,
                        TeamMemberRole  : member.TeamMemberRole,
                        UserId          : member.UserId,
                    } );
                } );
                this.acctTeam = tmpAcctTeam;
                this.loading = false;
            } else {
                this.toast(
                    'Cannot manage account team',
                    value.data.errorMessage,
                    'dismissable',
                    'error',
                );
                this.quit();
            }
        } else if ( value.error ) {
            console.error(value.error);
            this.toast( 'An error occurred', null, 'dismissable', 'error', );
            this.quit();
        }
    }


    /* helper to close out add/delete/edit modal */
    closeModal() {
        this.showModal = false;
        this.errorMsg = '';
        this.hasError = false;
        this.isAddEdit = false;
        this.isDelete = false;
        this.modalTitle = '';
        this.managingMember = null;
    }


    /* handles action from datatable and determines modal setup */
    handleAction(evt) {
        if ( evt.detail.row != null ) {
            this.managingMember = evt.detail.row.Id;
            switch(evt.detail.action.name) {
                case 'delete':
                    this.modalTitle = 'Delete Account Team Member';
                    this.isDelete = true;
                    this.showModal = true;
                    break;

                case 'edit':
                    this.modalTitle = 'Edit Account Team Member';
                    this.isAddEdit = true;
                    this.showModal = true;
                    break;

                default:
                    break;
            }
        } else {
            this.modalTitle = 'Add Account Team Member';
            this.isAddEdit = true;
            this.showModal = true;
        }
    }


    /* handles delete call for team member */
    handleDelete() {
        deleteAtm( { memberId: this.managingMember } )
            .then( res => {
                if ( res ) {
                    this.errorMsg = res;
                    this.hasError = true;
                } else {
                    this.hasError = false;
                    this.toast( 'Account Team Member was deleted.', null, 'dismissable', 'success', );
                    refreshApex(this.wiredManager);
                    this.closeModal();
                }
            } )
            .catch( err => {
                console.error(err);
            } );
    }


    /* */
    handleFormSubmit(evt) {
        evt.preventDefault();
        if (this.managingMember) {
            updateAtm( { memberId   : this.managingMember,
                         memberRole : this.template.querySelector("[data-api='TeamMemberRole']").value,
                         userId     : this.template.querySelector("[data-api='UserId']").value } )
                .then( res => {
                    if ( res ) {
                        this.errorMsg = res;
                        this.hasError = true;
                    } else {
                        this.hasError = false;
                        this.toast( 'Account Team Member was saved.', null, 'dismissable', 'success', );
                        refreshApex(this.wiredManager);
                        this.closeModal();
                    }
                } )
                .catch( err => {
                    console.error(err);
                } );
        } else {
            insertAtm( { acctId     : this.acctId,
                         memberRole : evt.detail.fields.TeamMemberRole,
                         userId     : evt.detail.fields.UserId } )
                .then( res => {
                    if ( res ) {
                        this.errorMsg = res;
                        this.hasError = true;
                    } else {
                        this.hasError = false;
                        this.toast( 'Account Team Member was added.', null, 'dismissable', 'success', );
                        refreshApex(this.wiredManager);
                        this.closeModal();
                    }
                } )
                .catch( err => {
                    console.error(err);
                } );
        }
    }


    /* navigates back to the parent account */
    quit() {
        this.dispatchEvent( new CustomEvent('quit') );
        // vv use this once NavigationMixin is working again
        /* this[NavigationMixin.Navigate]( {
            type: 'standard__recordPage',
            attributes: {
                actionName      : 'view',
                recordId        : this.acctId,
            },
        } ); */
    }


    /* helper method to fire toast event */
    toast(aTitle, aMessage, aMode, aVariant) {
        this.dispatchEvent( new ShowToastEvent( {
            title   : aTitle,
            message : aMessage,
            mode    : aMode,
            variant : aVariant,
        } ) );
    }

}
