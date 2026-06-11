import { LightningElement, api, wire, track } from 'lwc';
import getObjectName from '@salesforce/apex/tet1LwcController.getObjectName';
import getObjectApiName from '@salesforce/apex/tet1LwcController.getObjectApiName';
import getAllRelatedListNames from '@salesforce/apex/tet1LwcController.getAllRelatedListNames';
import getRecords from '@salesforce/apex/tet1LwcController.getRecords';

export default class Tet1LwcParentCard extends LightningElement {
    @api recordId;
    @track objectName = 'Demo';
    @track error;
    @track fieldMapParent = {};
    @track relatedObjects = [];
    @track recordsOfRelatedObject = {};
    @track activeSections = [];

    @wire(getObjectName, {recordId: '$recordId'})
    getObjectName({error, data}){
        if(data){
            this.objectName = data;
        }else if(error){
            this.error = error;
        }
    }

    @wire(getObjectApiName, {recordId: '$recordId'})
    getObjectApiName({error, data}){
        if(data){
            this.fieldMapParent = data;
        }else if(error){
            this.error = error;
        }
    }

    @wire(getAllRelatedListNames, {recordId: '$recordId'})
    getAllRelatedListNames({data, error}){
        if(data){
            console.log('data se'+data);
            
            this.relatedObjects = data;
            console.log('RL se'+this.relatedObjects);
        }else if(error){
            this.error = error;
        }
    }

    handleSectionToggle(event) {
        console.log('Event Details - '+JSON.stringify(event));
        this.activeSections = event.detail.openSections;
        this.activeSections.forEach(element => {
            getRecords({apiName : element})
            .then(result => {
                this.recordsOfRelatedObject[element] = result;
            })
        });
        console.log('records of related object - '+JSON.stringify(this.recordsOfRelatedObject));
        
    }

    

    handleClick(){
        console.log('related Object list '+this.relatedObjects);
        this.activeSections = this.relatedObjects;
        console.log('active Section list '+this.activeSections);
        this.activeSections.forEach(element => {
            getRecords({apiName : element})
            .then(result => {
                console.log('result - '+ JSON.stringify(result));
                
                this.recordsOfRelatedObject[element] = result;
                console.log('key wise - '+ JSON.stringify(this.recordsOfRelatedObject[element]));
                
            })
        });
        console.log('records of related object for all- '+JSON.stringify(this.recordsOfRelatedObject['Student__c']));
    }
    

    connectedCallback() {
        console.log(this.recordId);
    }
}