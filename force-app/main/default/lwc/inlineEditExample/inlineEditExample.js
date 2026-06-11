import { LightningElement, wire, track } from 'lwc';
import getContacts from '@salesforce/apex/UserController.getContacts';
import updateContacts from '@salesforce/apex/UserController.updateContacts';
import { refreshApex } from '@salesforce/apex';

const columns = [
    { label: 'Name', fieldName: 'Name', editable: true },
    { label: 'Email', fieldName: 'Email', editable: true }
];

export default class InlineEditExample extends LightningElement {
    columns = columns;
    @track data;
    @track draftValues = [];
    wiredData;

    @wire(getContacts)
    wiredContacts(result) {
        this.wiredData = result;
        if (result.data) {
            this.data = result.data;
        }
    }

    async handleSave(event) {
        const updatedFields = event.detail.draftValues;

        try {
            await updateContacts({ contacts: updatedFields });

            this.draftValues = [];

            await refreshApex(this.wiredData);

            alert('Records updated successfully!');
        } catch (error) {
            console.error(error);
        }
    }
}