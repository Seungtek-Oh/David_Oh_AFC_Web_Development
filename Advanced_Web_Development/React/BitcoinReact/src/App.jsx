const endpoint = "https://api.coindesk.com/v1/bpi/currentprice.json";
import {useState} from "react";
import axios from "axios";

const App = () => {
  const [money, setMoney] = useState(0);
  const [country, setCountry] = useState("USD");

  // const handleSubmit = (event) => {
  //   console.log(event.target.value);
  //   event.preventDefault();
  //   axios
  //   .get(endpoint)
  //   .then(response => {
  //     let {rate_float} = response.data.bpi[country];
  //     let moneySign = new Intl.NumberFormat("en-US", {
  //       style: "currency", 
  //       currency: country
  //     }).format(rate_float);
  //     setMoney(moneySign);
  //   })
  //   .catch(err => console.log(`Error retrieving data: ${err}`))
  // };

  const handleSubmit = async (event) => {
    event.preventDefault();
    let response = await axios.get(endpoint)

      try {
        let { rate_float } = response.data.bpi[country];
        let moneySign = new Intl.NumberFormat("en-US", {
          style: "currency",
          currency: country,
        }).format(rate_float);
        setMoney(moneySign);
      } catch(err) {
        console.log(`Error retrieving data: ${err}`)
      };
    };

  const handleChange = (event) => {
    setCountry(event.target.value)
  };

  return (
    <>
    <h1>Bitcoin Price Checker</h1>
    <form onSubmit={handleSubmit}>
      <input 
      type="radio" 
      name="country" 
      value="USD" 
      onChange={handleChange}
      />
      USD
      <input 
      type="radio" 
      name="country" 
      value="GBP" 
      onChange={handleChange}
      />
      GBP
      <input 
      type="radio" 
      name="country" 
      value="EUR"
      onChange={handleChange}
      />
      EUR
      <button type="submit">Get Price</button>
    </form>
    <h2>Current Price: {money}</h2>
     {/* need to see actual price - use state */}
    </>
  );
};

export default App;