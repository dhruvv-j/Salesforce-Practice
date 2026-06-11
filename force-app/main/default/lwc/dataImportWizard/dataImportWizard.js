import { LightningElement, track, api } from 'lwc';
import loadCSVData from '@salesforce/apex/DataImportController.loadCSVData';
import getObjectFields from '@salesforce/apex/DataImportController.getObjectFields';
import insertRecords from '@salesforce/apex/DataImportController.insertRecords';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class DataImportWizard extends LightningElement {
@api recordId;
@track csvData;
@track objectOptions = [
    { label: 'Account', value: 'Account' },
    { label: 'Contact', value: 'Contact' },
    { label: 'Lead', value: 'Lead' },
    { label: 'Opportunity', value: 'Opportunity' }
];
@track selectedObject;
@track fieldList = [];
@track columnOptions = [];
@track fieldMap = {};
showMapping = false;

// Handle file upload completion
handleUploadFinished(event) {
const uploadedFiles = event.detail.files;
if (uploadedFiles.length > 0) {
loadCSVData({ documentId: uploadedFiles[0].documentId })
.then(result => {
this.csvData = result; // Array of rows
this.parseCSVHeader(result[0]);
})
.catch(error => {
this.showToast('Error', 'Error reading CSV file', 'error');
});
}
}

// Parse CSV header to populate column mapping dropdowns
parseCSVHeader(headerRow) {
const headers = headerRow.split(',');
this.columnOptions = headers.map(header => {
return { label: header.trim(), value: header.trim() };
});
}

// Handle object selection and fetch fields
handleObjectSelection(event) {
this.selectedObject = event.detail.value;
getObjectFields({ objectName: this.selectedObject })
.then(result => {
this.fieldList = result;
this.showMapping = true;
})
.catch(error => {
this.showToast('Error', 'Error fetching fields', 'error');
});
}

// Handle column mapping
handleColumnMapping(event) {
const fieldApiName = event.target.dataset.apiName;
const csvColumn = event.detail.value;
this.fieldMap[fieldApiName] = csvColumn;
}

// Prepare and insert records
handleImportData() {
const recordsToInsert = this.csvData.slice(1).map(row => {
const rowValues = row.split(',');
let record = {};
for (let fieldApiName in this.fieldMap) {
const csvColumn = this.fieldMap[fieldApiName];
const columnIndex = this.columnOptions.findIndex(col => col.value === csvColumn);
record[fieldApiName] = rowValues[columnIndex];
}
return record;
});

insertRecords({ records: recordsToInsert, objectName: this.selectedObject })
.then(result => {
this.showToast('Success', 'Records inserted successfully', 'success');
})
.catch(error => {
this.showToast('Error', 'Error inserting records', 'error');
});
}

showToast(title, message, variant) {
this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
}
}