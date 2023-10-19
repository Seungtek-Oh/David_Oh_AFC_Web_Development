// Step 1: Install packages
const yesNo = require("yes-no-words")

/* My Solution
for (let i = 1; i <= 6; i++) {
    if (i % 2 === 1) {
console.log(yesNo.yesRandom());
    } else {
        console.log(yesNo.noRandom());
    }
}

output:
Fo shizzle
Naw
Sure thing
Negatory
Yis
Zero
*/

// JM's solution

let wordArray = []
for( let i = 0; i < 6; i++){
    wordArray.push(i % 2 === 0 ? yesNo.yesRandom() : yesNo.noRandom())
}
console.log(wordArray);

/* Output:
['Aye', 'Decline', 'Yis', 'Nay', 'Yessum', 'Reject']
*/

