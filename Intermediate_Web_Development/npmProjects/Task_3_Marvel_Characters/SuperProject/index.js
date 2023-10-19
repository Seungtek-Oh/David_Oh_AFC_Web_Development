const marvel = require('marvel-characters');

// 8a. random character
// console.log(marvel());

// 8b. Various Array methods
     // 1. Display the number of characters in the database
console.log(marvel.characters.length);
     // 2. Display only characters whose names start with "Man"
const marvelArray = marvel.characters
const result = marvelArray.filter((M) => M.startsWith("Man"));

if(result.length > 0){
    // The filter has found matching elements
    console.log(result);
} else {
    // The filter does not find any matching elements
    console.log("Does not exist");
}
//