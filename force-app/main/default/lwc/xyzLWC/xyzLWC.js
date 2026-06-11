import { LightningElement, api,wire } from 'lwc';
import getPicklistValues from '@salesforce/apex/getRecords.getPicklistValues';
import getOppsFromValue from '@salesforce/apex/getRecords.getOppsFromValue';
import { NavigationMixin } from "lightning/navigation";
import { encodeDefaultFieldValues } from "lightning/pageReferenceUtils";
import { updateRecord } from "lightning/uiRecordApi";

const COLUMNS = [
         {
                label: 'Date',
                fieldName: 'CreatedDate',
                editable: true,
                sortable: "true"
                
        },{
                label: 'Type',
                fieldName: 'Type',
                editable: true,
                
                
        }, {
                label: 'Account Name',
                fieldName: 'AccountName',
                editable: true
        },
        {
                label: 'Name',
                fieldName: 'opportunityLink',
                type: 'url',
                typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' },
                editable: true
                
        },{
                label: 'Quantity',
                fieldName: 'TotalOpportunityQuantity',
                editable: true,
                sortable: "true"
                
        }
        
];

export default class XyzLWC extends NavigationMixin(LightningElement) {

    @api plAPI;
    dataforTab = [];
    columns = COLUMNS;
    data;
    er;
    Stage;
    defaultSortDirection = 'asc';
    sortDirection;
    sortBy;
    currentPage = 1;
    pageSize = 10;
    totalPages = 0;
    paginatedData = [];
    
    @wire(getPicklistValues, {fld: '$plAPI'})
    getValues({data, error}){
        if(data){
            this.dataforTab = data;
        }
    }
    refresh(){
        console.log('called refresh');
        
        getOppsFromValue({fld: this.plAPI, fldValue: this.Stage}).then(result => {
            console.log(result);
            
            
            result = JSON.parse(JSON.stringify(result));
            result.forEach(res => {
                    res.opportunityLink = '/' + res.Id;
            });
            result = result.map(con => {
            return {
                ...con, 
                AccountName: con.Account ? con.Account.Name : ''
            }});
            this.data = result;
            console.log(result.length);
            
            this.totalPages = Math.ceil(result.length / this.pageSize);
            this.updatePaginatedData();
        }).catch(error => {
			this.er = error;
			
		})
       
        
    }

    handleClick(event){
        console.log('called handleClick');
        
         this.Stage = event.target.label;
         console.log(this.Stage+' '+this.plAPI);
        
        getOppsFromValue({fld: this.plAPI, fldValue: this.Stage}).then(result => {
            console.log(result);
            
            
            result = JSON.parse(JSON.stringify(result));
            result.forEach(res => {
                    res.opportunityLink = '/' + res.Id;
            });
            result = result.map(con => {
            return {
                ...con, 
                AccountName: con.Account ? con.Account.Name : ''
            }});
            this.data = result;
            this.totalPages = Math.ceil(result.length / this.pageSize);
            this.updatePaginatedData();
        }).catch(error => {
			this.er = error;
			
		})
        console.log(this.er);
        
    }

    handleRefresh(){
        console.log('called handleRefresh');
        this.refresh();
    }

    handleAdd(){
        console.log('called handleAdd');
        const fieldN = this.plAPI;
        const fieldV = this.Stage;
        this[NavigationMixin.Navigate]({
                type: "standard__objectPage",
                attributes: {
                    objectApiName: "Opportunity",
                    actionName: "new",
                },
                state:{
                    defaultFieldValues: encodeDefaultFieldValues({
                        fieldN: fieldV,
                        
                    })
                }
                });
    }

    onHandleSort(event) {
        console.log('called handleSort');
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        console.log('called sortData');
        let parseData = JSON.parse(JSON.stringify(this.data));
        
        let keyValue = (a) => {
            return a[fieldname];
        };
        
        let isReverse = direction === 'asc' ? 1: -1;
        
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; 
            y = keyValue(y) ? keyValue(y) : '';
            
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }

    handleSave(event) {
    console.log('called handleSave');
    this.draftValues = event.detail.draftValues;
    

    
    const recordInputs = this.draftValues.slice().map(draft => {
      const fields = { ...draft };
      
      return { fields };
    });
    

    
      
      const updatePromises = recordInputs.map(recordInput => updateRecord(recordInput));
      Promise.all(updatePromises).then(()=>{
        console.log('Data Updated');
        
      })
    }

    updatePaginatedData() {
        console.log('called updatePaginatedData');
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        console.log(start+' '+end);
        
        this.paginatedData = this.data.slice(start, end);
    }

    handlePrevious() {
        console.log('called Previous');
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }

    handleNext() {
        console.log('called handleNext');
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePaginatedData();
        }
    }

    get isPreviousDisabled() {
        return this.currentPage === 1;
    }

    get isNextDisabled() {
        return this.currentPage === this.totalPages;
    }
}