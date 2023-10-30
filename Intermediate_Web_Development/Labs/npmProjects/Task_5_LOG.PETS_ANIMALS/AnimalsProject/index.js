const Log = require('log.pets');
const animals = require('animals');

// Random animal's name
console.log(animals());
console.log(animals());

// Lion ASCII art to appear using the "Log.pets" package
console.log(Log.lion());

// Both animals and log packages
console.log(Log.zoo(animals(), animals(), animals()));

// Display number of animals available for the generator
console.log("# of animals in generator: " + animals.words.length);

// # of animals starting with G
const animalsArray = animals.words;
const result = animalsArray.filter((G) => G.startsWith("G"));
if (result.length > 0) {
    // The filter has found matching elements
    console.log(result); 
} else {
    // The filter did not find any matching elements
    console.log("No matches found.");
}
const fuzzyWuzzy = (bear) =>
return `Was a ${bear}`