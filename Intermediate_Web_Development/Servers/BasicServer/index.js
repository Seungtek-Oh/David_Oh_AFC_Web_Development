//FOUNDATION
// importing express
const express = require("express");
// Creating an instance of our server
// Giving us access to all the methods and stuff
// Express has to offer
const app = express();
//used for developer and tells server what 
// "channel" to listen for
const port = process.env.PORT || 3000;

// ROUTE HANDLERS
// root route handler
// Need to know two things - What is your verb? What is your route?
// Verbs - GET, POST, PUT, DELETE, others
// aka - HTTP methods
app.get("/", (request, response) => {
    // console.log(request)
    response.send("My first route handler");
});

// LISTENER
app.listen(port, () => console.log('Basic server running on port ${port}'));