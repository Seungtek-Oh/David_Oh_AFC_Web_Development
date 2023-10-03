$(document).ready(console.log("Connected"))

// $("h1").text("I am the Header")
$("h1").eq(2).text("I am the last header");
// or
// $("h1").last().text("I am the last header");

let result = $("h1").eq(1).text();
console.log(result);