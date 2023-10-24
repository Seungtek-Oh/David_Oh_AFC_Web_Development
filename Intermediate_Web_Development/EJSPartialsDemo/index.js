const express = require("express");
const app = express();
const port = process.env.PORT || 3000;
app.use(express.static("public"))

// express has a built-in body parser
app.use(express.json())
app.use(express.urlencoded({extended: true}))

app.get("/", (req, res) => {
    res.redirect("/home")
})

app.get("/home", (req, res) => {
    res.render("home.ejs");
})

app.get("/about", (req, res) => {
    res.render("about.ejs");
})

app.get("/contact", (req, res) => {
    res.render("contact.ejs");
})

app.get("/form", (req, res) => {
    res.render("form.ejs");
})

app.get("/submitData", (req, res) => {
    // We know there is a form and get method
    // data sent through url with a question mark
    // therefore it is in req.query object
    console.log(req.query)
    // we would extract data and use to consume an API
    res.send("Submitted")
})

app.post("/submitData", (req, res) => {
    // when using post, how is data sent?
    // req.body
    res.send("Submitted Post request")
})

app.get("/search", (req, res) => {
    res.send(req.query)
})

app.listen(port, () => console.log(`EJS Partials Demo on port ${port}`)
);