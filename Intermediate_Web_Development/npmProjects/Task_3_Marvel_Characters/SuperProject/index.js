const marvel = require('marvel-characters');

// 8a. random character
console.log(marvel());

// 8b. Various Array methods
// 1. Display the number of characters in the database
console.log("# of characters in the db: " + marvel.characters.length);
// 2. Display only characters whose names start with "Man"
const marvelArray = marvel.characters;
const result = marvelArray.filter((M) => M.startsWith("Man"));
if (result.length > 0) {
    // The filter has found matching elements
    console.log(result); 
} else {
    // The filter did not find any matching elements
    console.log("No matches found.");
}
// 3. Display "Iron Man" in your terminal, or an error message if does not exist
const result2 = marvelArray.filter((I) => I.startsWith("Iron") && I.endsWith("Man"));
if (result2.length > 0) {
    console.log(result2);
} else {
    console.log("No matches found.");
}
// 4. Display "Batman" in your terminal, or an error message if does not exist
const result3 = marvelArray.filter((B) => B.startsWith("Batman"));
if (result3.length > 0) {
    console.log(result3);
} else {
    console.log("No matches found.");
}