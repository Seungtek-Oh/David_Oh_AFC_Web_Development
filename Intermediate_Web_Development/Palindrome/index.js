const isPalindrome = (text) => {
    if (typeof text !== "string") return false;
    // transforms string into allowed case
    let lowercaseText = text.toLowerCase()

    let newText = "";
    for (const char of lowercaseText){
        newText += char.charCodeAt(0) > 96 && char.charCodeAt(0) < 123 
                            ? char 
                            : ""
    }
    console.log(newText)
    // converts string into an array, reverses,
    // and then back to a string
    let reversedText = newText.split("").reverse().join("")
    return newText === reversedText ? true : false;
};

// allows us to export many things
// at one time
module.exports = {
    isPalindrome,
};