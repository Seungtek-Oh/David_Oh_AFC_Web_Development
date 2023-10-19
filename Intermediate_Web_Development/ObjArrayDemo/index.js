// let dog = "woof"
// let cat = "meow"
// let bird = "chirp"

/*
let animalSpeak = {
    dog: dog,
    cat: cat,
    bird: bird
}
*/
let animalSpeak = {
    dog: "woof",
    cat: "meow",
    bird: "chirp"
}

// destructuring
let {dog, cat, bird} = animalSpeak
// let dog = animalSpeak.dog
// let cat = animalSpeak.cat
// let bird = animalSpeak.dog

console.log(animalSpeak.cat)
console.log(animalSpeak.dog)
console.log(animalSpeak.bird)
