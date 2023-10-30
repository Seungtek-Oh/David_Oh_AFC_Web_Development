const express = require('express');
const fetch = require('node-fetch');
const cookieParser = require('cookie-parser');
const app = express();
const port = process.env.PORT || 3000;

app.set('view engine', 'ejs');
app.use(express.static('public'));
app.use(cookieParser());

app.get('/', (req, res) => {
    const selectedCurrency = req.cookies.currency || 'USD';
    res.render('index', { bitcoinPrice: null, selectedCurrency });
});

app.get('/getPrice', async (req, res) => {
    try {
        const currency = req.query.currency || 'USD';
        const response = await fetch('https://api.coindesk.com/v1/bpi/currentprice.json');
        const data = await response.json();

        let bitcoinPrice;
        let selectedCurrency;


        switch (currency) {
            case 'USD':
                bitcoinPrice = parseFloat(data.bpi.USD.rate_float).toFixed(2);
                selectedCurrency = "$";
                break;
            case 'GBP':
                bitcoinPrice = parseFloat(data.bpi.GBP.rate_float).toFixed(2);
                selectedCurrency = "£";
                break;
            case 'EUR':
                bitcoinPrice = parseFloat(data.bpi.EUR.rate_float).toFixed(2);
                selectedCurrency = "€";
                break;
            default:
                bitcoinPrice = 'Invalid currency';
                selectedCurrency = 'USD'; // Default to USD for invalid currency
        }

        // Set a cookie to remember the selected currency
        res.cookie('currency', selectedCurrency);

        res.render('index', { bitcoinPrice, selectedCurrency });
    } catch (error) {
        console.error(error);
        res.render('index', { bitcoinPrice: 'Error fetching Bitcoin price.' });
    }
});

app.listen(port, () => {
    console.log(`Server is running on port ${port}`);
});
