import { LightningElement , wire} from 'lwc';
import getOpportunities from '@salesforce/apex/OpportunityController.getAllOpportunities';
import updateOpportunityStage from '@salesforce/apex/OpportunityController.updateOpportunityStage';
import { refreshApex } from '@salesforce/apex';

export default class Kanban extends LightningElement {
    stages = [];
    wiredResult;

    @wire(getOpportunities)
    wiredOpps(result){
    this.wiredResult = result;

    console.log('FULL RESULT:', result);

    if (result.data) {
        console.log('DATA:', result.data);
        this.formatData(result.data);
    } else if (result.error) {
        console.error('ERROR:', result.error);
    }
}

    formatData(data) {

        const stageMap = {};
        data.forEach(opp => {
            if (!stageMap[opp.StageName]) {
                stageMap[opp.StageName] = [];
            }
            stageMap[opp.StageName].push(opp);
        });

        this.stages = Object.keys(stageMap).map(stage => ({
            name: stage,
            opps: stageMap[stage]
        }));
        console.log('this is stages ', JSON.stringify(this.stages));
    }

    handleDragStart(event) {
        console.log('Drag Start event ', event);
        console.log('recordId ', event.target.dataset.id);
        event.dataTransfer.setData('recordId', event.target.dataset.id);
    }

    handleDrop(event) {
        console.log('Drop event ', event);
        const oppId = event.dataTransfer.getData('recordId');
        const newStage = event.currentTarget.dataset.stage;

        updateOpportunityStage({ oppId, newStage })
            .then(() => {
                return refreshApex(this.wiredResult);
            })
            .catch(error => {
                console.error(error);
            });
    }

    allowDrop(event) {
        event.preventDefault();
    }
}