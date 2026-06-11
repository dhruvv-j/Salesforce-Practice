import { LightningElement,api,track } from 'lwc';

export default class CartPageProductCard extends LightningElement {
    @api imageUrl;
    @api price;
    @api name;
    @api code;

    @track quantity = 1;
    increment(event){
        console.log(event.target.value);
        console.log('input quant'+this.template.querySelector('.quant').value);
        
        this.quantity++;
    }

    decrement (event){
        console.log(event.target.value);
        this.quantity > 0 && this.quantity--;
    }

    removeProd(){
        const removeEvent = new CustomEvent('removeprod',{
            detail : {
                'name' : this.name,
                'code' : this.code,
                'price': this.price,
                'imageUrl': this.imageUrl
            }
        });
        this.dispatchEvent(removeEvent);
    }
}