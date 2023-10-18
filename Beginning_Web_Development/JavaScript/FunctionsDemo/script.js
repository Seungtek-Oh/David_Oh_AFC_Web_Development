// Functions demo

// Define function
// Named function
// 1) Should only do one thing and one thing only
// 2) Return something
function doggy(){
    // build our logic/code to execute
    // console.log("Woof")
    return "Woof"
}

// call or invoke the function
// let result = doggy();
// console.log(result)
console.log(doggy());

// Annonymous functions
// invoking and defining the function at the same time
// Immediately invoked function expression
(function(){
    console.log("Hello!")
})()

// assign annonymous function to a variable
const kitty = function(){
    console.log("Hello")
}

// invoke this way
kitty()

// fat arrow function
// with explicit return
const showName = () => {
    return "Jon-Mikel"
}

// retrofit
// implied return 
const displayName = () => (
    "George" // comment here!
)

console.log(displayName());

// implied return
const nameDisplay = () => "Martha!"
console.log(nameDisplay());

// arguments and parameters
// arguments are what is passed into a function
// parameters are how values are received in a function
const fullname = (fname, lname) => `${fname} ${lname}`
console.log(fullname("JM", "Pearson"));

// only one argument
const kittyCat = speak => speak
console.log(kittyCat("Meow"));

// set default values
{let dummy = "George"
const ageCheck = (age = 21, fname = "Joe") =>{
    // let dummy = "Carol";
    // dummy = "Carol";
    return `${fname} is ${age} years old`
};
console.log(ageCheck())
console.log(ageCheck(16));
console.log(ageCheck(16, "Max"));
console.log(ageCheck(null, "Max"));
// console.log(dummy);
}

// create a fat arrow function called area
// return the area of two numbers passed in
// length x width for most quadrilaterals
// assume all rooms are default 10 x 12
// test with 10 x 2 = 20
const area = (length = 10, width = 12) => length * width
console.log(area()); // should return 120
console.log(area(10,2)); // should return 20
