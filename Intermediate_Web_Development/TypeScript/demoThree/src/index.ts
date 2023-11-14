// let people: string[] = ["Bob",     "Carol", "Ted", "Alice" ];

// const person = {
//     first_name: "JM",
//     last_name: "Pearson"
// }

// everything in Person is required
// type Person = {
//     fname: string,
//     lname: string,
//     age: number,
//     isMarried: boolean
// }

// But what if I want optional stuff
type Person = {
    fname: string,
    lname?: string,
    age: number,
    isMarried?: boolean
}

let person1: Person = {
    fname: "JM",
    lname: "Pearson",
    age: 101,
    isMarried: true
}

let person2: Person = {
    fname: "Max",
    age: 20
}

console.log(person1.age)

// will not allow us to add properties which have
// not been predefined
// person1.hasKids = true

let maritalStatus: boolean | undefined = person1.isMarried
console.log(maritalStatus);
let maritalStatus2 = person2.isMarried || false
console.log(maritalStatus2);
type Status = boolean | undefined
let maritalStatus3: Status = person2.isMarried

