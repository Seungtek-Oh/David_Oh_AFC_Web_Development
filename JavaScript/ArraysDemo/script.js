// let pets = ["Moxxi", 'Pickle', "Hootchie"];
// // let result = pets.toString();
// let result = pets.join(" * ");
// console.log(result);

// let nums = [1,2,3,56,78,9001];
// let newresult = nums.toString();
// console.log(newresult);

// let fruits = ["Banana", "Orange", "Apple", "Tangerine"];
// // let result = fruits.indexOf("Apple");
// // 2
// let result = fruits.indexOf("Mango");
// // -1 DOES NOT EXIST
// console.log(result);

// let pets = ["Moxxi", "Pickles", "Hootchie"] // remember by saying: "For each element, do something in that array"
// // pass a function inside of a function
// // this is called a callback function
// pets.forEach(function(element) {
//     // do something
//     console.log(element)
// });

// use this instead of the above
let pets = ["Moxxi", "Pickles", "Hootchie", "niCO's CAt", "pickles"]
// pass a function inside of a function
// this is called a callback function
// pets.forEach(element => console.log(element));
console.log(pets);
let result = pets.map(el => el.toLowerCase()).sort()
console.log(result);
console.log(pets);

// the below will make it into numerical order. If you do it with just sort, it will read the numbers as Strings and order them as such.
let nums = [1,2,5,10,100,3];
nums.sort((a,b) => a-b)
console.log(nums);

let wordArr = ["dog", "doggy", "cat", "Kitty"]
const wordLength = (word) => word.length > 3; // "doggy" and "Kitty"
let results = wordArr.filter(wordLength)
console.log(results);