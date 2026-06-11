import { LightningElement } from 'lwc';

export default class LifecycleLwc extends LightningElement {
    flag = true;
    arr  = ["Manoj", "Khushi", "Rahul"];
    arrAcc = [
        {
            "Name":"Jimmy",
            "NumberOfEmployees":"100"
        },
        {
            "Name":"Ipsita",
            "NumberOfEmployees":"100"
        }
    ];
    handleClick(){
        this.flag = false;
    }
    
    constructor(){
        super();
    }
    connectedCallback(){
        console.log("From Parent Component Connected");
    }
    renderedCallback(){
        console.log("From Parent Component Rendered");
    }
    disconnectedCallback(){
        console.log("From Parent Component DisConnected");
    }
    errorCallback(){
        console.log("From Parent Component errorCallback");
    }
}