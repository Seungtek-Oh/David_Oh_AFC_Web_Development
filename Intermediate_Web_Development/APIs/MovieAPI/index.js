require("dotenv").config();
const express = require("express");
const app = express();
const port = process.env.PORT || 3000;
// configurqtion data imported from config.js
const {url, options} = require('./config')

app.get("/", (req, res) => {
    res.redirect("/home")
});

app.get("/home", (req, res) => {
    res.render("home.ejs")
});

app.get("/nowplaying", (req, res) => {
    // what are we trying to do here? We moved the fetch above into the /nowplaying
    fetch(url, options)
    .then((response) => {
        if (response.ok) {
            return response.json();
        } else {
            throw Error("Unable to get data from database")
        }
    })
    .then((data) => {
        // what do we want to do with the parsed data?
        res.render("results.ejs", {data: data.results});
    })
    .catch((err) => console.log("error:" + err));
});

app.get("*", (req, res) => {
    res.render("error.ejs")
});

app.listen(port, () => console.log(`Movie app on port ${port}`));