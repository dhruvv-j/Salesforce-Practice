import { LightningElement } from 'lwc';

export default class ParentComponent extends LightningElement {
    recievedData
    RecievingData(event){
        this.recievedData = event.detail;
        console.log("Data rec => "+this.recievedData);
        
    }
}