const express = require('express')
const app = express()
const port = process.env.PORT || 3000

if(process.env.NODE_ENV !== "production") {
    // in order to use morgan
    const logger = require("morgan");
    // adds custom functionality to our app instance
    app.use(logger("dev"));
};

// in order to use post AND extract data from the body
// you need a body-parser
app.use(express.json())
app.use(express.urlencoded({extended:true}))

app.get("/", (req, res) => {
    res.redirect("/home");
});

// redirect route
app.get("/home", (req, res) => {
    res.send("Home Page")
});

// Another route
app.get("/dog", (req, res) => {
    res.send("Dog Route") // output: GET /dog 200 5.007 ms - 9 (9 bytes associated with Dog Route)
});

app.get("/sendData", (req, res) => {
    let { name, money } = req.params ;
    //let result;
    // if (isNaN(money)) {
        // 
    console.log(req)
    res.send(`${fname} is ${age} years old.`)
});

// Exercise: Build a route handler using /bank
// Using postman - variables called name and money

app.get("/bank", (req, res) => {
    let { name, money } = req.params
    res.send(isNaN(money)
    ? "Please submit again with a numerical value"
    : `${name} has $${+money + 10}`)
})

// Another route but with a param
app.get("/:dog", (req, res) => {
    res.send(`I am the ${req.params.dog} route`)
});

// post request
// 5 data points - lname, married, fname, age, city
app.post("/status", (req, res) => {
    // let {lname, married, fname, age, city} = req.body
    // res.send(`${lname} is married: ${married}. Lives in ${city}. ${fname} is ${age} years old.`)
let str = ""
//     Object.keys(req.body).forEach(el => {
//     str += req.body[el] + " "
//     }
// )
for (let key in req.body){
    str += `${key} : ${req.body[key]}\n`
    console.log(key)
}
res.send(str)
})

/* In order to use morgan
const logger = require("morgan")
app.use adds custom functionality to our app instance
app.use(logger("dev")) */


app.listen(port, ()=> console.log('Logger Server on port ${port}'));

/* Overall Notes:
Next Step: In Terminal, add $ npm i morgan -D. Always look at the method, status code in the console -> Network
Later, we will do a $ npm create vite Demo. After creation we will pick React then JavaScript */
