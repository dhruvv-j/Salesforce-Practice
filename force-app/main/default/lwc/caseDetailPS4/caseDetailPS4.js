import { LightningElement, api,wire,track } from 'lwc';
import caseDetail from '@salesforce/apex/getRecords.getCaseDetails';

export default class CaseDetailPS4 extends LightningElement {
    @api caseId
    caseD = {}
    @wire(caseDetail, {caseId: '$caseId'})
    caseDetails({data, error}){
        if(data){
            this.caseD = data;
        }
    }
    
}