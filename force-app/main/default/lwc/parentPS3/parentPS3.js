import { LightningElement, api } from 'lwc';

export default class ParentPS3 extends LightningElement {
    accountIds = [];
    handleAccountSelect(event){
        this.accountIds = event.detail;
        console.log(this.accountIds);
    }
}