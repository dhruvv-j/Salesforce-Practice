import { LightningElement, api} from 'lwc';

export default class SecondComponentChild extends LightningElement {
    @api recievedData;

    @api getValues(){
        console.log('Method Of Child Called from Parent');
    }
}