import { LightningElement, track,wire } from 'lwc';
import { subscribe, onError, unsubsribe } from 'lightning/empApi';
import getOrderLogs from '@salesforce/apex/OrderDashboardController.getOrderLogs';

export default class OrderDashboard extends LightningElement {

    channelName = '/event/Order_Event__e';
    subscription = null;

    @track orders = [];

    @wire(getOrderLogs)
    wiredLogs({ error, data }) {
        if (data) {
            this.orders = data.map(item => ({
                id: item.Id,
                orderName: item.Order_Name__c,
                customerName: item.Customer_Name__c,
                amount: item.Amount__c,
                message: item.Message__c,
                eventTime: item.Event_Time__c
            }));
        } else if (error) {
            console.error(error);
        }
    }
    columns = [
        { label: 'Order Name', fieldName: 'orderName' },
        { label: 'Customer Name', fieldName: 'customerName' },
        { label: 'Amount', fieldName: 'amount', type: 'currency' },
        { label: 'Message', fieldName: 'message' },
        { label: 'Event Time', fieldName: 'eventTime', type: 'date' }
    ];

    connectedCallback() {
        this.subscribeToEvent();
        this.handleError();
    }

    subscribeToEvent() {
        subscribe(this.channelName, -1, (event) => {
            const payload = event.data.payload;

            console.log('Payload - '+ JSON.stringify(payload));
            
            const newRecord = {
                id: Date.now(), // temporary unique key
                orderName: payload.Order_Name__c,
                customerName: payload.Customer_Name__c,
                amount: payload.Amount__c,
                message: payload.Message__c,
                eventTime: payload.Event_Time__c
            };

            // Add newest record on top
            this.orders = [newRecord, ...this.orders];
        }).then(response => {
            this.subscription = response;
            console.log('Subscribed to channel');
        });
    }

    handleError() {
        onError(error => {
            console.error('EMP API error: ', error);
        });
    }

    disconnectedCallback() {
    if (this.subscription) {
        unsubscribe(this.subscription, response => {
            console.log('Unsubscribed');
        });
    }
}
}