import { LightningElement, api } from 'lwc';

export default class ChildComponent extends LightningElement {
    sendValue;
    handleClick(){
        this.sendValue = this.template.querySelector('.textField').value;

        //creating event with value
        const selectedEvent = new CustomEvent(
            "sendv",
            {
                detail:this.sendValue
            }
        );
        this.dispatchEvent(selectedEvent);
    }
}