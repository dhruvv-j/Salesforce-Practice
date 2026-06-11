import { LightningElement, track, wire} from 'lwc';
import getAccountHierarchy from '@salesforce/apex/AccountController.getAccountHierarchy';
import { NavigationMixin } from "lightning/navigation";
import { deleteRecord } from 'lightning/uiRecordApi';
import { refreshApex } from "@salesforce/apex";


const columns = [
    { label: 'Account Name', fieldName: 'name' },
    { label: 'Employees', fieldName: 'employees', type: 'number' },
    { label: 'Phone', fieldName: 'phone', type: 'phone' },
    { label: 'Owner', fieldName: 'owner' },
    { label: 'City', fieldName: 'city' },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View', name: 'view' },
                { label: 'Delete', name: 'delete' }
            ]
        }
    }
];


export default class SelfGrid extends NavigationMixin(LightningElement) {

    columns = columns;
    paginatedData = [];
    wiredResult;
    data = [];
    pageSize = 5;
    currentPage = 1;
    totalPages = 0;


    @wire(getAccountHierarchy)
    wiredAccounts(result) {
        this.wiredResult = result;
        if (result.data) {
             this.data = result.data ;
             this.totalPages = Math.ceil(this.data.length / this.pageSize);
             this.updatePaginatedData();
        } else if (result.error) {
            console.error(result.error);
        }
    }
    recordPageUrl;
    handleRowAction(event) {
        const action = event.detail.action.name;
        const row = event.detail.row;
        console.log('this is the action', action);
        console.log('this is the row Id ', row.id);

        if (action === 'view') {
            console.log('view action clicked');
            this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                objectApiName: 'Account',
                recordId: row.id,
                actionName: "view",
            },
        });
        } else if (action === 'delete') {
            console.log('this is deletion of row ', row.id);
             deleteRecord(row.id).then(res => {
                console.log('this is result after deletion', JSON.stringify(res));
                return refreshApex(this.wiredResult);
             }).catch(error => {
                console.log('this is the error while deletion ', error);
             })
            console.log('Delete', row);
        }
    }

     updatePaginatedData() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedData = this.data.slice(start, end);
    }
    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePaginatedData();
        }
    }
    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }

    get isPreviousDisabled() {
        return this.currentPage === 1;
    }

    get isNextDisabled() {
        return this.currentPage === this.totalPages;
    }
}