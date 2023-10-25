const express = require("express")
const app = express()
const port = process.env.PORT || 3000

// https://dog.ceo/api/breeds/image/random
const baseUrl = "https://dog.ceo/api"

app.get("/", (req, res) => {
    res.redirect("/home")
})

app.get("/home", (req, res) =>{
    res.render("home.ejs", {data: "https://images.dog.ceo/breeds/australian-shepherd/leroy.jpg"})
})



app.get("/getImage", (req, res) => {
    // console.log("Button Clicked")
    let route = "breeds/image/random"
    let endpoint = `${baseUrl}/${route}`
    fetch(endpoint) // fetch (access) our endpoint
    .then(response => { 
        // probably receiving JSON
        if(response.ok){
        return response.json() // send to next part of the chain
        } else {
            throw Error("Issues with request")
        }
    })
    .then(parsedData => { 
        // do something with parsed data
        let imageUrl = parsedData.message // for lab 4, movies will be an array of objects. Add CSS to Lab 3 or 4. Dropdown box for breed the user wants to select.
        res.render("home.ejs", {data: imageUrl})
    })
    .catch(err => {
        console.log(err);
        res.render("error.ejs")
    })
})

// Star handler will redirect anything else on the page to the error.ejs page
app.get("*", (req, res) => {
    res.render("error.ejs")
})

app.listen(port, () => console.log(`Dog API on port ${port}`))