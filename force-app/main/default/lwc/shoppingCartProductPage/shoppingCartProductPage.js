import { LightningElement, track } from 'lwc';
import getProducts from '@salesforce/apex/shoppingCartController.getProducts';

export default class ShoppingCartProductPage extends LightningElement {

    @track isScreen1 = true; // Show screen 1 (form)
    @track isScreen2 = false; // Show screen 2 (grid)
    products = [];
    

    connectedCallback(){
        this.loadData();
    }

    loadData(){
        return getProducts().then(res => {
            this.products = res;
            console.log(JSON.parse(JSON.stringify(this.products)));
            
        }

        ).catch();
    }

    // Save the Account record to the database
    showCart() {
            // Switch to Screen 2 to show the newly inserted account

            this.isScreen1 = (this.isScreen1 == false) ? true : false;

            this.isScreen2 = !this.isScreen1;
    }

    productInCart = [];
    addToCart(event){
        const prodDetails = {
            'name' : event.target.name,
            'code' : event.target.code,
            'price': event.target.price,
            'imageUrl': event.target.imageUrl,
            'quantity' : event.target.quantity
        };
        console.log('From Parent Click');
        
        console.log(event.target.code);
        
        const exist = this.productInCart.some(prod => JSON.stringify(prod) === JSON.stringify(prodDetails));
        if(!exist){
            this.productInCart.push(prodDetails);
        }else{

        }
        
        // const code = event.detail;
        console.log(this.productInCart);
        

    }

    removeProd(event){
        const prodDetails = {
            'name' : event.target.name,
            'code' : event.target.code,
            'price': event.target.price,
            'imageUrl': event.target.imageUrl,
            'quantity': event.target.quantity
        };
        console.log('before filter'+this.productInCart);
        this.productInCart = this.productInCart.filter((prod) => JSON.stringify(prod) != JSON.stringify(prodDetails));
        console.log('After filter'+this.productInCart);
        
    }
}