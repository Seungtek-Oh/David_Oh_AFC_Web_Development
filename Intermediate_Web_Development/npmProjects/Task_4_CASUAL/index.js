var casual = require('casual');

var sentence = casual.sentence;
var city = casual.city;
casual.define('point', function() {
    return {
        x: Math.random(),
        y: Math.random()
    };
});

var point = casual.point;

console.log("Hello there " + casual.name + "!");
console.log("How was your trip to " + casual.country + "?");
console.log("Did you get to visit " + casual.city + "?");
console.log("I sure do hope you had a wonderful time.");
console.log("Is your phone number still " + casual.phone + "?");
console.log("I will try to give you a call sometime. By the way, I want to send you a fresh loaf of bread at your address of: " + "\n\n" + casual.address + ".");
console.log("\nWell, I will see you soon. I will be visiting sometime before " + casual.month + ".");
console.log("Until then, farewell!");