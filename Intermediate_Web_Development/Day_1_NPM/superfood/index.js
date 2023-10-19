const superfood = require("superfood")

/* const foodArr = []
for( let i = 0; i < 5; i++){
    foodArr.push(superfood.random())
}
console.log(foodArr);
console.log(superfood.all);
console.log(superfood.all.length);
*/

// gives us everything
//let result = superfood.all.slice(-5)
//console.log(result);

let result = superfood.all.filter(el => {
    return el.length >= 8
})
console.log(result.length);