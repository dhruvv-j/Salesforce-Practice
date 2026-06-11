import { LightningElement, api, track } from 'lwc';

export default class MyFirstComp extends LightningElement {
    a = 'Dhruv'
    fullName = '';
    @api recordId;
    @track objectJ = {'firstName':'','secName':''};

    debugObject(obj){
        console.log('Inside Debug Object');
        console.log(obj);
        console.log('After Parse');
        console.log(JSON.parse(JSON.stringify(obj)));
    }

    handleClick(){
        console.log(this.objectJ);
        
        

        let fN = this.template.querySelector('[data-id="firstN"]').value;
        let lN = this.template.querySelector('.lastName').value;
        this.objectJ.firstName = fN;
        this.objectJ.secName = lN;

        this.debugObject(this.objectJ);
        console.log(this.objectJ);
        

    }


    handle(){
        this.template.querySelector('c-second-component-child').getValues();
        console.log('IN');
        console.log(this.a);
        console.log('after a');
        this.fullName = fN +' '+lN;
        console.log('before fullN');
        console.log(this.fullName);
        console.log('after fullN');
    }
    renderedCallback(){
        console.log(this.recordId);
    }
}