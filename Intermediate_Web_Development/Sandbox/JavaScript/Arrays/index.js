// JavaScript Array length
// The 'length' property returns the length (size) of an array:

const fruits = ["Banana, "Orange", "Apple", "Mango"];
let size = fruits.length
// output: 4

// The JavaScript method toString() converts an array to a string of (comma separated) array values.

const fruits = ["Banana", "Orange", "Apple", "Mango"];
document.getElementById("demo").innerHTML = fruits.toString();
// output: Banana,Orange,Apple,Mango

// The join() method also joins all array elements into a string. It behaves just like toString(), but in addition you can specify the separator:

const fruits = ["Banana", "Orange", "Apple", "Mango"];
document.getElementById("demo").innerHTML = fruits.join(" * ");
// output: Banana * Orange * Apple * Mango

// Popping and Pushing
// When you work with arrays, it is easy to remove elements and add new elements. This is what popping and pushing is:
// Popping items out of an array, or pushing items into an array.

// The pop() method removes the last element from an array:
