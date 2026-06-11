import { LightningElement, wire } from 'lwc';
import recordAcc from '@salesforce/apex/getRecords.recordAcc';


const columns = [
        { label: 'Name', fieldName: 'Name'},
        {label: 'Phone', fieldName: 'Phone'},
        {label:'Industry', fieldName: 'Industry'},
        
    ]



export default class DatatablePS3 extends LightningElement {
    
    columns = columns;
    data;
    @wire(recordAcc)
    accounts({data,error}){
        if(data){
            this.data= data;
        }
    }

    
    listOfAccountIds = [];
    selected(event){
        console.log(event.detail.selectedRows);
        this.listOfAccountIds = event.detail.selectedRows.map(row=>row.Id);
        console.log(this.listOfAccountIds);
        const accEvent = new CustomEvent('accountselect',{
            detail: this.listOfAccountIds
        });

        this.dispatchEvent(accEvent);
         
    }
    
}