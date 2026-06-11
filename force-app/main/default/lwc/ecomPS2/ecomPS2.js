import { LightningElement, api } from 'lwc';

export default class EcomPS2 extends LightningElement {
    valuePrice = 'All';
    valueRating = 'All';
    valueCategory = 'All';
    optionCategory = [];
    selectedCategory;
    selectedPrice;
    selectedRating;
    @api productsToShow = [];
    
    jsonInput = {
  "categories": [
    {
      "id": 1,
      "name": "Electronics",
      "products": [
        {
          "id": 101,
          "name": "Smartphone",
          "description": "Latest model smartphone with a 6.5-inch display.",
          "price": 699,
          "stockStatus": "In Stock",
          "image": "Provide image URL for Smartphone here",
          "rating": 5,
          "reviews": [
            {
              "user": "Rahul Sharma",
              "rating": 5,
              "comment": "Amazing phone, great value for money!"
            }
          ]
        },
        {
          "id": 102,
          "name": "Laptop",
          "description": "A high-performance laptop with Intel i7 processor.",
          "price": 999,
          "stockStatus": "Out of Stock",
          "image": "Provide image URL for Laptop here",
          "rating": 3,
          "reviews": [
            {
              "user": "Priya Verma",
              "rating": 3,
              "comment": "Decent laptop but a bit overpriced."
            }
          ]
        }
      ]
    },
    {
      "id": 2,
      "name": "Clothing",
      "products": [
        {
          "id": 201,
          "name": "T-Shirt",
          "description": "Comfortable cotton t-shirt available in various colors.",
          "price": 25,
          "stockStatus": "In Stock",
          "image": "Provide image URL for T-shirt here",
          "rating": 3,
          "reviews": [
            {
              "user": "Ankit Mehra",
              "rating": 3,
              "comment": "Good fit, but color faded after one wash."
            }
          ]
        }
      ]
    },
    {
      "id": 3,
      "name": "Home Appliances",
      "products": [
        {
          "id": 301,
          "name": "Air Conditioner",
          "description": "Energy-efficient AC with smart controls.",
          "price": 499,
          "stockStatus": "In Stock",
          "image": "Provide image URL for Air Conditioner here",
          "rating": 4,
          "reviews": [
            {
              "user": "Sneha Iyer",
              "rating": 4,
              "comment": "Cools the room quickly and operates quietly."
            }
          ]
        }
      ]
    }
  ]
}

    get optionPrice() {
        return [
            { label: 'All', value: 'all' },
            { label: 'Low to High', value: 'lowToHigh' },
            { label: 'High to Low', value: 'highToLow' },
        ];
    }
    get optionRating() {
        return [
            { label: 'All', value: 'all' },
            { label: 'Low to High', value: 'lowToHigh' },
            { label: 'High to Low', value: 'highToLow' },
        ];
    }
    connectedCallback(){
        this.optionCategory = this.jsonInput.categories.map(item =>({
        label: item.name,
        value: item.name.replace(/\s+/g, '_').toLowerCase()
        }))
        this.optionCategory.push({label: 'All', value: 'all'});
        this.productsToShow = this.jsonInput.categories.flatMap(item => item.products);

    }
    
    handleClick(){
        this.selectedCategory = this.template.querySelector('.category').value;
        if(this.selectedCategory === 'all'){
            this.productsToShow = this.jsonInput.categories.flatMap(item => item.products);
        }
        else{
            for(let i=0; i<this.jsonInput.categories.length; i++){
                if(this.jsonInput.categories[i].name.replace(/\s+/g, '_').toLowerCase() === this.selectedCategory){
                    this.productsToShow = this.jsonInput.categories[i].products;
                    break;
                }
            }
        }
        console.log(this.productsToShow);
        this.selectedPrice = this.template.querySelector('.price').value;
        this.selectedRating = this.template.querySelector('.rating').value;

        if(this.selectedPrice != 'all' && this.selectedRating != 'all' || this.selectedPrice != 'all' && this.selectedRating === 'all') {   
            if(this.selectedPrice === 'lowToHigh'){
                this.productsToShow.sort((a, b) => a.price - b.price);
            }else if(this.selectedPrice === 'highToLow'){
                this.productsToShow.sort((a, b) => b.price - a.price);
            }
        }
        if(this.selectedPrice === 'all' && this.selectedRating != 'all') {   
            if(this.selectedRating === 'lowToHigh'){
                this.productsToShow.sort((a, b) => a.rating - b.rating);
            }else if(this.selectedRating === 'highToLow'){
                this.productsToShow.sort((a, b) => b.rating - a.rating);
            }
        }
    }
}