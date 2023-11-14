class Human {
    private fname: string;
    private lname: string;
    private age: number;
    private isMarried: boolean;

    constructor(fname: string, lname: string, age: number, isMarried: boolean) {
        this.fname = fname;
        this.lname = lname;
        this.age = age;
        this.isMarried = isMarried
    }

    public getFullName = (): void => {
        console.log(`Your name is ${this.fname} ${this.lname}`)
    };
}

let person3 = new Human("Michael", "Myers", 33, false);
person3.getFullName();