import { LightningElement, track } from 'lwc';
import getOpportunitiesByStage from '@salesforce/apex/OpportunityControllers.getOpportunitiesByStage';
import deleteOpp from '@salesforce/apex/OpportunityControllers.deleteOpp';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class OpportunityStageClub extends NavigationMixin(LightningElement) {

    @track stages = [];
    @track stageData = [];
    selectedStage = '';

    connectedCallback() {
        this.loadData();
    }

    loadData() {
        getOpportunitiesByStage()
            .then(result => {
                this.stages = Object.keys(result);

                this.stageData = this.stages.map(stage => ({
                    stage: stage,
                    records: result[stage],
                    isOpen: false
                }));
            });
    }

    // Stage Selection
    handleStageClick(event) {
        this.selectedStage = event.target.dataset.stage;
    }

    getStageClass(stage) {
        return stage === this.selectedStage
            ? 'tab selected'
            : 'tab';
    }

    // Accordion Toggle
    toggleSection(event) {
        const clicked = event.currentTarget.dataset.stage;

        this.stageData = this.stageData.map(item => ({
            ...item,
            isOpen: item.stage === clicked ? !item.isOpen : false
        }));
    }

    // Delete
    deleteRecord(event) {
        const id = event.currentTarget.dataset.id;

        deleteOpp({ oppId: id })
            .then(() => {
                this.showToast('Success', 'Record Deleted', 'success');
                this.loadData();
            });
    }

    // Edit (you can expand modal logic)
    editRecord(event) {
        this.showToast('Info', 'Edit modal opens here', 'info');
    }

    // Navigation
    navigateToRecord(event) {
        const id = event.currentTarget.dataset.id;

        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: id,
                actionName: 'view'
            }
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
    get computedStages() {
    return this.stages.map(stage => ({
        name: stage,
        className: stage === this.selectedStage ? 'tab selected' : 'tab'
    }));
}

get processedStageData() {
    return this.stageData.map(item => ({
        ...item,
        icon: item.isOpen ? 'x' : '+'
    }));
}
}