const express = require("express")
const app = express()
const port = process.env.PORT || 3000
const baseUrl = "https://api.coindesk.com/v1/bpi/currentprice.json"

app.use(express.static("public"))
app.use(express.json())
app.use(express.urlencoded({extended: true}))

app.get("/", (req, res) => {
    res.redirect("/home")
})

app.get("/home", (req, res) =>{
    res.render("home.ejs", {data: "https://api.coindesk.com/v1/bpi/currentprice.json"})
})

app.get("/getPrice", (req, res) => {
    // console.log("Button Clicked")
    let route = "currentprice.json"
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
        let priceUrl = parsedData.message 
        res.render("home.ejs", {data: priceUrl})
    })
    .catch(err => {
        console.log(err);
        res.render("error.ejs")
    })
})

app.get("*", (req, res) => {
    res.render("error.ejs")
})

app.listen(port, () => console.log(`Bitcoin Price API on port ${port}`))