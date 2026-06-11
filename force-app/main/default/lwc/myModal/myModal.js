import { api } from 'lwc';
import LightningModal from 'lightning/modal';

export default class MyModal extends LightningModal {
    @api header = 'Are you sure?';
    @api body = 'Select an option:';
    @api options = [];

    handleOptionClick(event) {
        const action = event.target.dataset.value;
        if(action == 'Cancel'){
            this.close();
        }else if(action == 'Proceed'){
            this.close(action);
        }
    }
}