const express = require("express")
const app = express()
const port = process.env.PORT || 3000

app.get("/", (req, res) => {
    res.redirect("/home")
});

app.get("/home", (req, res) => {
    res.render("home.ejs")
});

app.get("*", (req, res) => {
    res.render("error.ejs")
});

app.listen(port, () => console.log(`Movie app on port ${port}`));