const express = require("express");
const app = express();
const port = process.env.PORT || 3000;
// same as the next two lines
const {person, people} = require("./fakedata")
// const people = require("./fakedata").people
// const person = require("./fakedata").person

// STYLING requires 3 things
// 1) link a style StyleSheet
// 2) create style sheet in SPECIFIC location - public folder
// 3) tell the server where to find style sheet
app.use(express.static("public"))

app.get("/", (req, res) => {
  res.redirect("/home");
});

app.get("/home", (req, res) => {
  // render can take two arguments
  // 1 - file to be rendered
  // 2 - data sent as an JS object
  let dog = "Woof!";
  let animals = ["elephant", "dodo bird", "cat"];
  res.render("home.ejs", { dog, animals });
});

app.get("/people", (req, res)=>{
 
  res.render("home.ejs", {animals: [],
                          person,
                          people})
})



app.listen(port, () => console.log(`EJS Demo on port ${port}`));