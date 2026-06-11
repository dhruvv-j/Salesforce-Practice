import { LightningElement, wire, track } from 'lwc';
import getContacts from '@salesforce/apex/MassUpdateController.getContacts';
import updateContacts from '@salesforce/apex/MassUpdateController.updateContacts';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Email', fieldName: 'Email' }
];

export default class MassUpdateSingle extends LightningElement {

    @track data = [];
    @track selectedRows = [];
    @track showPanel = false;

    @track selectedField = '';
    @track fieldValue = '';

    wiredResult;

    columns = columns;

    fieldOptions = [
        { label: 'Name', value: 'Name' },
        { label: 'Email', value: 'Email' }
    ];

    @wire(getContacts)
    wiredContacts(result) {
        this.wiredResult = result;
        if (result.data) {
            this.data = result.data;
        }
    }

    handleSelection(event) {
        this.selectedRows = event.detail.selectedRows;
    }

    togglePanel() {
        if (!this.selectedRows.length) {
            this.showToast('Error', 'Select at least one record', 'error');
            return;
        }
        this.showPanel = !this.showPanel;
    }

    handleFieldChange(event) {
        this.selectedField = event.detail.value;
    }

    handleValueChange(event) {
        this.fieldValue = event.target.value;
    }

    async handleUpdate() {

        if (!this.selectedField || !this.fieldValue) {
            this.showToast('Error', 'Fill all fields', 'error');
            return;
        }

        const updatedRecords = this.selectedRows.map(row => {
            return {
                Id: row.Id,
                [this.selectedField]: this.fieldValue
            };
        });

        try {
            await updateContacts({ contacts: updatedRecords });

            this.showToast('Success', 'Records updated successfully', 'success');

            this.showPanel = false;

            await refreshApex(this.wiredResult);

        } catch (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}