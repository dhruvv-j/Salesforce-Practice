import { LightningElement } from 'lwc';

export default class DashboardPS4 extends LightningElement {
    caseId;
    handleCaseSelect(event){
        this.caseId = event.detail;
    }
}