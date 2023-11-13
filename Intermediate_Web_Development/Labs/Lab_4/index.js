const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

require('dotenv').config()

app.use(express.static('public'));
app.use(express.json());
app.use(express.urlencoded({extended: true}));


const urlNowPlaying = 'https://api.themoviedb.org/3/movie/now_playing?language=en-US&page=1';

options = {
    method: 'GET',
    headers: {
        accept: 'application/json',
        Authorization: process.env.TMDB_TOKEN
    }
};

const getData = async function (url) {
    try {
        const response = await fetch(url, options);
        if (!response.ok) console.log('something went wrong')
        const obj = await response.json();
        return obj;
    } catch (error) {
        console.error(error);
        return 0;
    }
};

const render = async function (req, res, page, url) {
    const data = await getData(url);
    if (!data || data.total_results === 0) return res.render('error.ejs', {error: 'something went wrong. error from fetch'});
    return res.render(page, {data: data.results});
}

app.get('/', (req, res) => {
    res.redirect('/home');
});

app.get('/home', async (req, res) => {
    return render(req, res, 'index.ejs', urlNowPlaying)
});

app.get('/now-playing', async (req, res) => {
    return render(req, res, 'results.ejs', urlNowPlaying)
});

app.get('/search', async (req, res) => {
    const urlSearch = `https://api.themoviedb.org/3/search/movie?query=${req.query.search}1`;
    return render(req, res, 'results.ejs', urlSearch)
});

app.post('/movies', async (req, res) => {
    return render(req, res, 'results.ejs', urlNowPlaying)
});

app.get('*', (req, res) => {
    res.render('error.ejs', {error: `default error page`});
});

app.listen(port, () => {
    console.log(`Now Playing server running on port ${port}`);
});
