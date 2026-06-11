import { LightningElement } from 'lwc';
import {createMessageContext,subscribe} from "lightning/messageService";
import sampleLMS from "@salesforce/messageChannel/lmsMessage__c";

export default class OrderDetailPS6 extends LightningElement {
    context = createMessageContext();
    subscription = null;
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
            
        })
        
    }
}