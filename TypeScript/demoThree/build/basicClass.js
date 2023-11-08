"use strict";
class Human {
    constructor(fname, lname, age, isMarried) {
        this.getFullName = () => {
            console.log(`Your name is ${this.fname} ${this.lname}`);
        };
        this.fname = fname;
        this.lname = lname;
        this.age = age;
        this.isMarried = isMarried;
    }
}
let person3 = new Human("Michael", "Myers", 33, false);
person3.getFullName();
