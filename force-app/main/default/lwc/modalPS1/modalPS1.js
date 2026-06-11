import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import MyModal from 'c/myModal';

export default class ModalPS1 extends NavigationMixin(LightningElement) {
    //demoResult = 'unset';

    async handleDemoModal(event) {
        const objectApiName = event.target.dataset.object;
        const result = await MyModal.open({
            // LightningModal
            size: 'small',
        });
        console.log(result);
        if(result == 'Proceed'){
            this.demoResult = result;
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes:{
                    objectApiName: objectApiName,
                    actionName: 'new'
                }
            })
        }
    }
}