let asciiHeart = require("ascii-heart");

// default
console.log(asciiHeart());

// modified width and weight
console.log(asciiHeart(15, 15));

// modified to display small hearts within heart
console.log(asciiHeart(40,40, {fill: "❤"}));

// modified to display a different emoji within heart
console.log(asciiHeart(40,75, {fill: "🤩"}));
