import { LightningElement,api } from 'lwc';
import LightningModal from 'lightning/modal';

export default class EcomModalPS2 extends LightningModal {
    @api stock;
    @api price;
    @api rating;
    @api description;
    @api name;
    
    handleOptionClick(event) {
        const action = event.target.dataset.value;
        if(action == 'Cancel'){
            this.close();
        }
    }
}