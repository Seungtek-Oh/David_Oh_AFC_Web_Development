// control the flow of our code
// let age = 20;

// if(age >= 21){
//     console.log("Yo!! You can drink!")
// } else if (age < 21) {
//     console.log("Yo!!! Max!! You aint old enough!")
// } else {
//     console.log("You are good to go")
// }

// Below is the same as above. It is a valid code.

// if (age > 21) console.log("Yo!! You can drink!")
// else if (age < 21) console.log("Yo!!! ..")
// else console.log("You are good to go")

// if(age === 21){
//     //stuff
// }

// if (age < 21)  {
//     //stuff
// }

// if(isNaN(age)){
//     //stuff
// }

// different example below

// let age = 20;

//ternary operators

// if(age > 21) {
//     console.log("You can drink");
// } else {
//     console.log("Sorry!")
// }
// console.log(age > 21 ? "You can drink!" : "Nope")
// ? = if ; age > 21 = this ; "You can drink!" = true ; else "Nope"

// Below is another example of a ternary operator
// let age = 20;

// let result = age > 21 ? "You can drink" : "Nope"
// console.log(result)

// Below is a quarternary operator example
// let result = age > 21
//              ? "you can drink" // if true
//              : age < 21
//                  ? "Sorry"
//                  : "You are okay"

// iterating: below is the standard way to write a finite range of numbers
for(let i = 5; i <= 100; i++) {
    // console.log(i)
    if(i%2 === 0){
        console.log(i);
    }
}
