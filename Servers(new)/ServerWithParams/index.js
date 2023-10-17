const express = require('express')
const app = express()
const port = process.env.PORT || 3000

// root route
app.get("/", (req, res) => {
    // res.redirect("https://amazon.com"
    res.redirect("/home")
})

// redirect route
app.get("/home", (req, res) => {
    res.send("I am the home page!")
})

app.get("/:doggy", (req, res) => {
    // console.log(req)
    res.end(req.params.doggy)
})

app.get("/doggy", (req, res) => {
    res.send("I am the doggy route")
})

app.get("/doggy/cat", (req, res) => {
    res.send("I am the doggy/cat route")
})

app.get("/:doggy/cat", (req, res) => {
    res.send("I am the doggy/cat route")
})

// build a handler = /bank/<your name>/account/<dollar amount>
// Route handler send back something that says, <your name> has $<dollar amount>

app.get("/bank/:name/account/:money", (req, res) => {
    let {name, money} = req.params
    // let result;
    // if (isNaN(money)){
    //     result = "Please submit again with a numerical value"
    // }else{
    //     result = `${name} has $${+money + 10}`
    // }
    res.send(isNaN(money) 
    ? "Please submit again with a numerical value"
    : `${name} has $${+money + 10}` )
    // res.send(`${name} has $${money}`)
})


app.listen(port, ()=> console.log('Params Server on port ${port}'));
