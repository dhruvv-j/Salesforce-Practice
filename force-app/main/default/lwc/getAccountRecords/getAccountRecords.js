import { LightningElement, wire } from 'lwc';
import fetchRecords from '@salesforce/apex/getRecords.records';
export default class GetAccountRecords extends LightningElement {
    // @wire(fetchRecords) accRecords;
    accRecords;
    handleClick(){
        let se = this.template.querySelector('.search').value;
        console.log(se);
        fetchRecords({'searchName':se}).then(data=>{
            console.log(data);
            this.accRecords = data;
        })
    }
    renderedCallback(){
        console.log('Mai Chala');
        //console.log(this.accRecords);
    }
}