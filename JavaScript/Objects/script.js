// JS objects

var person = {
    name: "Walter White",
    age: 50,
    city: "Albugeurgue",
    hobbies: "Cooking"
}

//This is dot notation;
person.name;
// This is bracket notation;
person["name"]; // <- you can pass variables in here

// Updating an object

var person = {
    name: "Walter White",
    age: 50,
    city: "Albuquerque",
    hobbies: "Cooking"
}

//This is dot notation:
person.name = "Heisenberg"
person["hobbies"] = "Cooking blue stuff";

// We can also create an empty object and add the data in
// This assigns an empty array to person variable
var person = {}

// These assign values to person object names
person.name = "Walter White";
person.age = 50;
person.family = ["Skylar", "Flynn", "Holly"]; 
// array within the person object
person.city = "Albuquerque";
person.smart = true; //boolean
person.associates = { //associates object inside person object
    friend: "Jesse",
    enemy: "Gus",
};
person.hobbies = "Cooking";

let newPerson = JSON.stringify(person)
newPerson