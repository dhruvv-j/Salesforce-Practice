import { LightningElement,api } from 'lwc';
import myResource from "@salesforce/resourceUrl/PImage";
import myResources from "@salesforce/resourceUrl/SmartPhoneImage";
import myModal from "c/ecomModalPS2";

export default class EcomProdCardPS2 extends LightningElement {
    @api imageUrl;
    @api stock;
    @api price;
    @api rating;
    @api description;
    @api name;

    get imageUrl() {
        let fileName = this.name.toLowerCase().replace(/\s+/g, '')+'.png';
        return `${myResource}/${fileName}`;
    }

    async handleModal(event){ 
        await myModal.open({
            size: 'small',
            name: this.name,
            price: this.price,
            rating: this.rating,
            stock: this.stock,
            description: this.description,
        })
    }
}