let dog: string = "woof";
// here is my comment on data types
let money: number = 1234;

let isMarried: boolean = false;

const getMoney = (num: number): number => {
    return num + 100;
};

console.log(getMoney(12));
// getMoney("woof")

// define the basic function and parameters
let multiply: (x: number) => number;
multiply = (y) => y * 3;
console.log(multiply(3))
multiply = (z) => z * 3 + 2 - 12;
console.log(multiply(5))

// an array of names
let names: string[] = ["George", "Martha", "Bob"];
let newNames: Array<string> = ["Ben", "Johnny", "Sue"];
let numbers: number[] = [1, 2, 3, 4 , 5];
let newNumbers: Array<number> = [6, 7, 8, 9, 10];
