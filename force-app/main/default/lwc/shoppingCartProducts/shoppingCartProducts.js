import { LightningElement,api } from 'lwc';


export default class ShoppingCartProducts extends LightningElement {
    @api imageUrl;
    @api price;
    @api name;
    @api code;

    addToCart(){
        //console.log(event.target.value);
        //console.log(event.target.dataset.abc);
        console.log('code - '+ this.code);
        
        const cusEvent = new CustomEvent('proddetail', {
            detail: this.code,
        });

        
        this.dispatchEvent(cusEvent);
        console.log('cus Event - '+cusEvent);
    }
}