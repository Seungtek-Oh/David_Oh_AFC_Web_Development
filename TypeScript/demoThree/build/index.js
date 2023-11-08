"use strict";
// let people: string[] = ["Bob",     "Carol", "Ted", "Alice" ];
let person1 = {
    fname: "JM",
    lname: "Pearson",
    age: 101,
    isMarried: true
};
let person2 = {
    fname: "Max",
    age: 20
};
console.log(person1.age);
// will not allow us to add properties which have
// not been predefined
// person1.hasKids = true
let maritalStatus = person1.isMarried;
console.log(maritalStatus);
let maritalStatus2 = person2.isMarried || false;
console.log(maritalStatus2);
let maritalStatus3 = person2.isMarried;
