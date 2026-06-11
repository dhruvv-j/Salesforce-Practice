import { LightningElement, wire } from 'lwc';
import getCaseRecords from '@salesforce/apex/getRecords.getCaseRecords';
import summaryOfCase from '@salesforce/apex/getRecords.summaryCaseRecords';

const columns = [
    { label: 'Case Number', fieldName: 'CaseNumber'},
    { label: 'Subject', fieldName: 'Subject'},
    { label: 'Priority', fieldName: 'Priority'},
    { label: 'Status', fieldName: 'Status'},
    { label: 'Created Date', fieldName: 'CreatedDate'}
];
export default class CaseRecordsPS4 extends LightningElement {
    columns = columns;
    data;
    summary = [];
    @wire(summaryOfCase)
    caseSummary({data, error}){
        if(data){
            this.summary = data;
            //console.log(JSON.parse(JSON.stringify(data)));
        }
    }

    @wire(getCaseRecords)
    cases({data, error}){
        if(data){
            this.data = data;
        }
    }   

    selectedCase = [];
    selected(event){
        this.selectedCase = event.detail.selectedRows.map(row=>row);
        const action = new CustomEvent('caseselect',{
            detail: this.selectedCase[0].CaseNumber
        })
        this.dispatchEvent(action);
        console.log(this.selectedCase);
    }
}