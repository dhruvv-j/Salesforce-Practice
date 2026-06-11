import { LightningElement, api, wire } from 'lwc';
import getContact from '@salesforce/apex/getRecords.getContact';
const columns = [
    { label: 'Contact Name', fieldName: 'Name' },
    { label: 'Account Name', fieldName: 'AccountName' },
    { label: 'Email', fieldName: 'Email' },
    { label: 'Phone', fieldName: 'Phone' }
];

export default class ContactDatatablePS3 extends LightningElement {
    @api accountIds
    columns = columns;
    data;
    @wire(getContact, {accountIds: '$accountIds'})
    contacts({data,error}){
        if(data){
            this.data = data.map(con => {
            return {
                ...con, // copy all existing fields
                AccountName: con.Account ? con.Account.Name : ''
            }
        });
    }
    }

}