import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import getValidFromYears from '@salesforce/apex/getRecords.getValidFromYears';
const columns = [
    { label: 'Title', fieldName: 'Document_Name__c'},
    { label: 'Valid From', fieldName: 'Valid_From__c', sortable: "true"},
    { label: 'Valid To', fieldName: 'Valid_To__c', sortable: "true"},
    { label: 'Document Type', fieldName: 'Document_Type__c'},
    { label: 'Valid', fieldName: 'Active__c'},
    {
        type: "button", label: 'View', initialWidth: 100, typeAttributes: {
            
            name: 'View',
            title: 'View',
            disabled: false,
            value: 'view',
            iconPosition: 'left',
            iconName:'utility:preview',
            variant:'Neutral'
        }
    },
]
export default class DocumentPP1 extends NavigationMixin(LightningElement) {
    value;
    valueValid;
    columns = columns;
    defaultSortDirection = 'asc';
    sortDirection;
    sortBy;
    
    data = [];
    loadData(){
        getValidFromYears({DocumentType: this.value, Valid: this.valueValid}).then(result =>{
            console.log(result);
            const groupByYear = result.reduce((acc, doc) => {
                const y = new Date(doc.Valid_From__c).getFullYear();

                if(!acc[y]){
                    acc[y] = [];
                }

                acc[y].push(doc);
                return acc;
            },{});
            console.log(groupByYear);
            this.data = Object.keys(groupByYear).map(year => ({
                year: year,
                documents: groupByYear[year]
            }));
            console.log(this.data);
        }).catch(error=>{
            console.log(error);
        })
    }

    connectedCallback(){
        this.loadData();
    }
    get options() {
        return [
            { label: 'Identity Proof', value: 'Identity Proof' },
            { label: 'Address Proof', value: 'Address Proof' },
            { label: 'Education Proof', value: 'Education Proof' },
        ];
    }

    get optionsValid() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' }
        ];
    }

    handleChange(event) {
        this.value = event.detail.value;
        //this.valueValid = this.template.querySelector('.valid').value;
        //console.log("Change Kr di valid");
        this.loadData();
    }

    handleChangeValid(event) {
        //this.value = this.template.querySelector('.type').value;
        this.valueValid = event.detail.value;
        //console.log("Change Kr di valid");
        this.loadData();
    }

    handleClick(){
        this[NavigationMixin.Navigate]({
                type: "standard__objectPage",
                attributes: {
                    objectApiName: "Document__c",
                    actionName: "new",
                },});
    }

    callRowAction(event) {
        const recId = event.detail.row.Id;
        
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recId,
                objectApiName: "Document__c",
                actionName: "edit"
            }
        })
    }

    onHandleSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }
}