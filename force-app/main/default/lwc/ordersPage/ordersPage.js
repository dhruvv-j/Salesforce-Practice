import { LightningElement, track } from 'lwc';
import getOrders from '@salesforce/apex/LazyLoadingController.getOrders';
import getOrderDetails from '@salesforce/apex/LazyLoadingController.getOrderDetails';
import getOrderItems from '@salesforce/apex/LazyLoadingController.getOrderItems';
import { NavigationMixin } from 'lightning/navigation';
import {loadStyle} from 'lightning/platformResourceLoader';
// import COLORS from '@salesforce/resourceUrl/colors';

// const actions = [
//     { label: 'Edit', name: 'edit'},
//     { label: 'View', name: 'view' },
//     { label: 'View Summary', name: 'summary'},
// ];
const orderItemColumn = [
    { label: 'Product Name', fieldName: 'Product2.Name' },
    { label: 'Quantity', fieldName: 'Quantity' },
    { label: 'Unit Price', fieldName: 'UnitPrice' },
    { label: 'Total Price', fieldName: 'TotalPrice' },
];

const columns = [
    { label: 'Order ID', fieldName: 'OrderNumber' },
    { label: 'Order Date', fieldName: 'EffectiveDate' },
    { label: 'Account Name', 
        fieldName: 'accountLink',
        type:'url', 
        typeAttributes:{label: {fieldName: 'AccountName'}, target: '_blank'} 
    },
    { label: 'Status', 
        fieldName: 'Status', 
        cellAttributes:{
            class:{fieldName:'statusColor'}
        } 
    },
    {
            type: 'button',
            typeAttributes: { label: 'View', name: 'view' },
    },
    {
            type: 'button',
            typeAttributes: { label: 'Edit', name: 'edit' },
    },
    {
            type: 'button',
            typeAttributes: { label: 'View Summary', name: 'summary' },
    },
    // {
    //     type: 'button',
    //     typeAttributes: {
    //         rowActions: actions,
    //         //menuAlignment: 'right'
    //     }
    // }
];

//define row actions

export default class OrdersPage extends NavigationMixin(LightningElement) {

    @track isScreen1 = true;
    @track isScreen2 = false;

    orders = [];
    error;
    columns = columns;
    rowLimit = 1;
    rowOffSet = 0;
    recordId;

    @track orderDetail = {
        "name" : '',
        "date"  : '',
        "status": '',
        "amount":'',
    };
    startDate = null;
    endDate = null;
    orderId = null;
    @track orderItemColumn = orderItemColumn;
    items = [];

    // isCssLoaded = false

    connectedCallback() {
        this.loadData();
    }

    //2026-03-29 00:00:00 - 2026-03-30 00:00:00 
    loadData() {
        console.log('load Data Called');
        
        return getOrders({ limitSize: this.rowLimit, offset: this.rowOffSet, startdate: this.startDate, enddate: this.endDate, orderId: this.orderId })
            .then(result => {
                console.log(this.rowLimit +' - '+this.rowOffSet);
                console.log('Inside Load '+this.orderId + ' - '+this.startDate+' - '+this.endDate);
                
                console.log('Result '+ result);
                let updatedRecords = [...this.orders, ...result];
                this.orders = updatedRecords;
                console.log('Inside Load data '+JSON.stringify(this.orders));
                
                this.orders = this.orders.map(od => {
                    return {
                        ...od, 
                        AccountName: od.Account ? od.Account.Name : ''
                    }
                });

                this.orders.forEach(od =>{
                    od.accountLink = '/'+od.AccountId;
                });

                this.orders = this.orders.map(item => {
                    let statusColor = item.Status == 'Draft' ?  "slds-text-color_error":"slds-text-color_success";
                    return {
                        ...item,
                        "statusColor":statusColor
                    }
                });

                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                console.log('Error from Load - '+JSON.stringify(this.error));
                
                this.orders = undefined;
            });
    }

    loadMoreData(event) {
        const currentRecord = this.orders;
        const { target } = event;
        target.isLoading = true;

        this.rowOffSet = this.rowOffSet + this.rowLimit;
        this.loadData()
            .then(() => {
                target.isLoading = false;
            });
    }

    //Handle action click event
    handleRowLevelAct(event) {
        this.recordId = event.detail.row.Id
        console.log(this.recordId);
        
        const actionName = event.detail.action.name;



        switch (actionName) {
            case 'view':
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Order',
                        actionName: 'view'
                    }
                });
                break;
            case 'edit':
                this.showLoadingSpinner = true;
                this[NavigationMixin.Navigate]({
                    type: 'standard__objectPage',
                    attributes: {
                        recordId: this.recordId,
                        objectApiName: 'Order',
                        actionName: 'edit'
                    }
                });
                break;
            case 'summary':
                this.showLoadingSpinner = true;
                getOrderDetails({recordId: this.recordId}).then(results => {
                    this.orderDetail['name'] = results.OrderNumber;
                    this.orderDetail['amount'] = results.TotalAmount;
                    this.orderDetail['date'] = results.CreatedDate;
                    this.orderDetail['status'] = results.Status;
                })

                getOrderItems({recordId: this.recordId}).then(results => {
                    this.items = results;
                })

                console.log(this.orderDetail);
                
                this.showSummary();
                
                break;

        }
    }

    showSummary() {
        this.isScreen1 = (this.isScreen1 == false) ? true : false;
        this.isScreen2 = !this.isScreen1;
    }

    handleSearch(){
        this.startDate = this.template.querySelector('.startdate').value == '' ? null: this.template.querySelector('.startdate').value;
        this.endDate = this.template.querySelector('.enddate').value == '' ? null: this.template.querySelector('.enddate').value;
        this.orderId = this.template.querySelector('.orderid').value;
        this.orders = [];
        console.log('Inside Search '+ this.orderId);
        console.log('Inside Search '+ this.startDate);
        console.log('Inside Search '+ this.endDate);
        
        console.log(this.rowLimit +' - '+this.rowOffSet);
        
        this.rowLimit = 1;
        this.rowOffSet = 0;
        
        console.log(this.rowLimit +' - '+this.rowOffSet);

        this.loadData();
        console.log('Inside Search '+this.orders);
    }

    
    // renderedCallback(){ 
    //     if(this.isCssLoaded) return
    //     this.isCssLoaded = true
    //     loadStyle(this, COLORS).then(()=>{
    //         console.log("Loaded Successfully")
    //     }).catch(error=>{ 
    //         console.error("Error in loading the colors")
    //     })
    // }

}