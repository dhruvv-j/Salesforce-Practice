import { LightningElement } from 'lwc';
import {createMessageContext,subscribe} from "lightning/messageService";
import sampleLMS from "@salesforce/messageChannel/lmsMessage__c";

const columns = [
    {label: 'Order Id', fieldName: 'orderId'},
    {label: 'Customer Name', fieldName: 'name'},
    {label: 'Item', fieldName: 'item'},
    {label: 'Quantity', fieldName: 'quantity'},
    {label: 'Status', fieldName: 'status'}
]
export default class OrderRecentPS6 extends LightningElement {
    subscription = null;
    listOfData= [];
    context = createMessageContext();
    size = 0;
    columns = columns;

    data = {
        name: '',
        item: '',
        quantity: '',
        orderId: '',
        status : '',
        ordered: false
    }
    connectedCallback(){
        this.subscription = subscribe(this.context, sampleLMS, (message) => {
            console.log(message);
            this.data = message;
            this.listOfData = [...this.listOfData, this.data];
            console.log(this.listOfData);
            
            this.size = this.listOfData.length;
        })
    }
}