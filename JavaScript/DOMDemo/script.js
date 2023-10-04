// console.dir(document)
// document.URL;
// document.head;
// document.links;
// document.getElementsByID();
// document.getElementsByClassName();
// document.getElementsByTagName();
// document.querySelector();
// document.querySelectorAll();

// textContent
// document.querySelector("li").textContent;
// document.querySelector("li").texctContent = "Sold out! Check again tomorrow.";

// innerHTML
// document.querySelector("ul").innerHTML;
// document.querySelector("li").innerHTML = "Chocolate <b>Hazelnut</b> Croissant";

// getAttribute and setAttribute
// add the link below to your HTML file
// <a href="http://www.costco.com>Shop at Costco</a>"

// Run this in the console
// document.querySelector("a").getAttribute("href");
// document.querySelector("a").setAttribute("href", "http://www.amazon.com");

// addEventListener
// add a button to your HTML file and run this in the console js file
// document.querySelector("button").addEventListener("click", function() {
//  alert("How's it going?");
// })

// Another Example
// document.querySelector("h1").addEventListener("mouseover", function*() {
//    document.querySelector("p").textContent = "Cheesecake bites";
// })

let fruit = document.getElementById("fruit")
fruit.style.color = "red" // font color
fruit.style.fontSize = "36px" // font size
fruit.style.border = "blue solid 10px"

let liArray = document.getElementsByTagName("li")
console.log(liArray[0].textContent)
// liArray[0].textContent = "Sold Out"

let liQuery = document.querySelector("li")
liQuery.innerHTML = "Chocolate <b>Hazelnut</b> Croissant" 

let hrefLink = document.querySelector("a")
console.log(hrefLink.getAttribute("href"))
hrefLink.setAttribute("href", "http://www.amazon.com/")

let btn = document.getElementsByTagName("button")
btn[0].addEventListener("click", () => alert("Clicked"))

// I want to select first h1
let h1 = document.getElementsByTagName("h1")
// get content
let originalText = h1[1].innerText
// when user clicks on it, change font to red
// h1[0].addEventListener("click", () => h1[0].style.color = "red")
// h1[0].addEventListener("mouseover", () => h1[1].innerText = "Cheesecake Bites")
// h1[0].addEventListener("mouseout", () => h1[1].innerText = originalText)

// selector
let image = document.getElementsByTagName("img")
// styling
image[0].style.height = "400px"
image[0].style.width = "400px"
// replace with a different image
image[0].src = "./Assets/generic2.jpeg"
image[0].alt = "generic2"