require('dotenv').config();
const express = require("express");
const app = express();
const port = process.env.PORT || 3000;
const {url, options} = require('./config');

app.set('view engine', 'ejs');
app.use(express.static('public'));

app.get("/", (req, res) => {
    res.render('index');
});

app.get("/now-playing", (req, res) => {
    // what are we trying to do here? We moved the fetch above into the /nowplaying
    fetch(url, options)
    .then((response) => {
        if (response.ok) {
            return response.json();
        } else {
            throw Error("Unable to get data from database.")
        }
    })
    .then((data) => {
        // what do we want to do with the parsed data?
        res.render("results.ejs", {data: data.results});
    })
    .catch((err) => console.log("error:" + err));
});

app.get('/search', async (req, res) => {
    try {
        const query = req.query.q;
        const response = await
        fetch(`https://api.themoviedb.org/3/search/movie?api_key=${TMDB_TOKEN}&query=${query}`);
        const data = await response.json();
        res.render('results', {movies: data.results });
    } catch (error) {
        res.render('error', { message: "Unable to get data from database."});
    }
});


app.get("*", (req, res) => {
    res.render("error.ejs")
});

app.listen(port, () => console.log(`Movie app on port ${port}`));