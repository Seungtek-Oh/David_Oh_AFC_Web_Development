let sliderimg = document.querySelector('.slider-img');
let images = ['Assets/espresso.jpg', 'Assets/cappuccino.jpg', 'Assets/latte.jpg', 'Assets/house_coffee.jpg', 'Assets/mocha.jpg'];
let i = 0;

function prev() {
    if(i <= 0) i = images.length;
    i--;
    setImg();
}

function next() {
    if(i >= images.length - 1) i = -1;
    i++;
    setImg();
}

function setImg() {
     sliderimg.src ="images[i]";
}