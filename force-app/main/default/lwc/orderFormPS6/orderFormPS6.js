import { LightningElement } from 'lwc';
import {createMessageContext,publish,releaseMessageContext} from "lightning/messageService";
import sampleLMS from "@salesforce/messageChannel/lmsMessage__c";
import insertOrder from '@salesforce/apex/getRecords.insertOrder';

export default class OrderFormPS6 extends LightningElement {
    context = createMessageContext();
    data = {
        name: '',
        item: '',
        quantity: '',
        orderId: '',
        status : '',
        ordered: false
    }

    handleClick() {
    const nameField = this.template.querySelector('.name');
    const itemField = this.template.querySelector('.item');
    const quantityField = this.template.querySelector('.quantity');

    let isValid = true;

    if (!nameField.value) {
        nameField.setCustomValidity('Name is required');
        isValid = false;
    } else {
        nameField.setCustomValidity('');
    }

    if (!itemField.value) {
        itemField.setCustomValidity('Item is required');
        isValid = false;
    } else {
        itemField.setCustomValidity('');
    }

    if (!quantityField.value) {
        quantityField.setCustomValidity('Quantity is required');
        isValid = false;
    } else {
        quantityField.setCustomValidity('');
    }

    nameField.reportValidity();
    itemField.reportValidity();
    quantityField.reportValidity();

    if (!isValid) {
        return; 
    }

    
    this.data.name = nameField.value;
    this.data.item = itemField.value;
    this.data.quantity = quantityField.value;
    this.data.orderId = 'ORD' + Date.now();
    this.data.status = 'Order Placed';
    this.data.ordered = true;

    insertOrder({
        
        name: this.data.name,
        item: this.data.item,
        quantity: this.data.quantity,
        orderId: this.data.orderId,
        
    }).then(()=>{
        console.log(this.data);
    })
    .catch(error => {
        console.error(error);
    });

    console.log(this.data);
    publish(this.context, sampleLMS, this.data);
}
    // handleClick(){
    //     this.data.name  = this.template.querySelector('.name').value;
    //     this.data.item = this.template.querySelector('.item').value;
    //     this.data.quantity = this.template.querySelector('.quantity').value;
    //     this.data.orderId = 'ORD' + Date.now();
    //     this.data.status = 'Order Placed';
    //     this.data.ordered = true;
    //     console.log(this.data);
    //     publish(this.context,sampleLMS,this.data);
    // }
    get options(){
        return [
            { label: 'A', value: 'A' },
            { label: 'B', value: 'B' },
            { label: 'C', value: 'C' },
        ];
    }
}