import { LightningElement } from 'lwc';
import saveRecordsOfAcc from '@salesforce/apex/saveAccRecords.saveRecords';
import Toast from 'lightning/toast';
import { NavigationMixin } from "lightning/navigation";
import { encodeDefaultFieldValues } from "lightning/pageReferenceUtils";




export default class CreateRecords extends NavigationMixin(LightningElement) {
    message; 
    recId = '';
    // pageRef = {
    //             type: "standard__recordPage",
    //             attributes: {
    //                 recordId: this.recId,
    //                 objectApiName: "Account",
    //                 actionName: "view",
    //             },
    //             };
    handleNew(){
        console.log('Handle New In');
        
        this[NavigationMixin.Navigate]({
                type: "standard__objectPage",
                attributes: {
                    objectApiName: "Account",
                    actionName: "new",
                },
                state:{
                    defaultFieldValues: encodeDefaultFieldValues({
                        Name: "Cyntexa",
                        NumberOfEmployees: 10000
                    })
                }
                });
                console.log('Handle New Out');
    }
    handle(){
        console.log('Handle Ke Andar');
        
        this[NavigationMixin.Navigate]({
                type: "standard__recordPage",
                attributes: {
                    recordId: this.recId,
                    objectApiName: "Account",
                    actionName: "edit",
                },
                });
        console.log('Handle Bye Bye');
    }
    handleClick(){
        let NameOfAcc = this.template.querySelector('.Name').value;
        let NumberOfEmployeesOfAcc = this.template.querySelector('.NumberOfEmployees').value;

        saveRecordsOfAcc({'Name': NameOfAcc, 'NumberOfEmployees': NumberOfEmployeesOfAcc}).then(result=>{
            this.message = result;
            this.recId = result;
            Toast.show({
            label: 'Success',
            message: result,
            mode: 'sticky',
            variant: 'success'
        }, this);
            console.log(result);
        })
    }
}