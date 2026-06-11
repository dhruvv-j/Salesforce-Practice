import { LightningElement, wire } from 'lwc';
import getOpenOpp from '@salesforce/apex/getRecords.getOpenOpp';
import filteredOpp from '@salesforce/apex/getRecords.getFilteredOpp';
import updateOpp from '@salesforce/apex/getRecords.updateOpp';

const columns = [
    {label: 'Name', fieldName: 'Name'},
    {label: 'Stage Name', fieldName: 'StageName'},
    {label: 'Close Date', fieldName: 'CloseDate'}
];
export default class OpportunityPS5 extends LightningElement {
data;
columns = columns;
rowOffset = 0;
draftValues = [];

get options() {
        return [
            { label: 'Prospecting', value: 'Prospecting' },
            { label: 'Qualification', value: 'Qualification' },
            { label: 'Needs Analysis', value: 'Needs Analysis' },
            { label: 'Value Proposition', value: 'Value Proposition' },
            { label: 'Id. Decision Makers', value: 'Id. Decision Makers' },
            { label: 'Perception Analysis', value: 'Perception Analysis' },
            { label: 'Proposal/Price Quote', value: 'Proposal/Price Quote' },
            { label: 'Negotiation/Review', value: 'Negotiation/Review' },
            { label: 'Closed Won', value: 'Closed Won' },
            { label: 'Closed Lost', value: 'Closed Lost' },
        ];
    }

    connectedCallback(){
        this.loadOpenOpp();
    }

    loadOpenOpp(){
        getOpenOpp()
        .then(result => {
            // Force reactivity by creating new objects for each row
            this.data = result.map(row => ({ ...row }));
            console.log('Called getOpenOpp');
            console.log(this.data);
        })
        .catch(error => {
            console.error(error);
        });
    }

    handleClick(){
        const searchTerm = this.template.querySelector('.searchTerm').value;
        filteredOpp({sT: searchTerm}).then(result => {
            this.data = result;
        })

        console.log(searchTerm);

    }

    selectedOpps = [];
    selected(event){
        this.selectedOpps = event.detail.selectedRows.map(row=> row.Id);
        
    }

    handleChange(event){
        this.value = event.detail.value;
        console.log(this.value);
        console.log(this.selectedOpps);
        
        updateOpp({stage: this.value, oppIds: this.selectedOpps})
        .then(() => {
            console.log('Called update Opp');
            this.selectedOpps = [];
            this.loadOpenOpp();
        })
        .catch(error => {
        console.error('Apex Error:', JSON.stringify(error));
        });
    }
}