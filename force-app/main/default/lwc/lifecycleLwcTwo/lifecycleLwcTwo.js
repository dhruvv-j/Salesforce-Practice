import { LightningElement } from 'lwc';

export default class LifecycleLwcTwo extends LightningElement {
    constructor(){
        super();
    }
    connectedCallback(){
        console.log("From Child Component Connected");
    }
    renderedCallback(){
        console.log("From Child Component Rendered");
    }
    disconnectedCallback(){
        console.log("From Child Component DisConnected");
    }
    errorCallback(){
        console.log("From Child Component errorCallback");
    }
}