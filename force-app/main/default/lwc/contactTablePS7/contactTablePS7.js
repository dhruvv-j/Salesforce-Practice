import { LightningElement, wire, track } from 'lwc';
import getContactForPS7 from '@salesforce/apex/getRecords.getContactForPS7';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';

const actions = [
    { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
];

const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Email', fieldName: 'Email' },
    { label: 'Lead Source', fieldName: 'LeadSource' },

    {
        label: 'Account Name',
        fieldName: 'AccountId',
        type: 'button',
        typeAttributes: {
            label: { fieldName: 'AccountName' },
            name: 'view_account',
            variant: 'base'
        }
    },

    {
        type: 'action',
        typeAttributes: { rowActions: actions }
    }
];

export default class ContactTablePS7 extends NavigationMixin(LightningElement) {

    columns = columns;

    @track data;
    wiredResult;

    @track showViewModal = false;
    @track showEditModal = false;
    @track showAccountModal = false;

    recordId;
    accountId;

    @wire(getContactForPS7)
    contacts(result) {
        this.wiredResult = result;

        if (result.data) {
            this.data = result.data.map(con => {
                return {
                    ...con,
                    AccountName: con.Account ? con.Account.Name : '',
                    AccountId: con.AccountId
                };
            });
        }
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        switch (actionName) {
            case 'view':
                this.recordId = row.Id;
                this.showViewModal = true;
                break;

            case 'edit':
                this.recordId = row.Id;
                this.showEditModal = true;
                break;

            case 'delete':
                this.deleteRow(row.Id);
                break;

            case 'view_account':
                this.accountId = row.AccountId;
                this.showAccountModal = true;
                break;
        }
    }

    deleteRow(recordId) {
        if (confirm('Are you sure you want to delete this record?')) {
            deleteRecord(recordId)
                .then(() => {
                    this.showToast('Success', 'Record Deleted', 'success');
                    return refreshApex(this.wiredResult);
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                });
        }
    }

    handleSuccess() {
        this.showToast('Success', 'Record Updated', 'success');
        this.showEditModal = false;
        refreshApex(this.wiredResult);
    }

    handleError(event) {
        this.showToast('Error', event.detail.message, 'error');
    }

    handleNew() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'new'
            }
        });
    }

    handleRecent() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'recent'
            }
        });
    }

    closeModal() {
        this.showViewModal = false;
        this.showEditModal = false;
        this.showAccountModal = false;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}