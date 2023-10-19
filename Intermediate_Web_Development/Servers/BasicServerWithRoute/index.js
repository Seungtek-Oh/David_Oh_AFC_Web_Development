const express = require('express')
const app = express()
const port = process.env.PORT || 3000

// root route
app.get("/", (req, res) => {
    res.redirect("/home")
})

// redirect route
app.get("/home", (req, res) => {
    res.send("I am the home page!")
})

// /dog
app.get("/dog", (req, res) => {
    res.send("I am the dog")
})

// star handler
app.get("*", (req, res) => {
    console.log("Triggered")
    // res.send("I have no idea what you want!")
})

// different responses
// .send()
// .end()
// .json()
// .redirect()

app.listen(port, ()=> console.log('Basic server with routing on port ${port}'));

// So to check, open up Chrome and type in 'localhost:3000' for the root route.
// This will see the get method
// To check the get dog method, then type in 'localhost:3000/dog' to view
// The star handler will show whatever the user inputs a non-existing method
// i.e. localhost:3000/cat <- This doesn't exist