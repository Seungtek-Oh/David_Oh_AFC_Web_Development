import { useState } from "react";
import axios from "axios";
const endpoint = "https://dog.ceo/api/breeds/image/random";

const App = () => {
  const [image, setImage] = useState("https://images.dog.ceo/breeds/beagle/n02088364_17689.jpg");
    
  {/* 4 things when making a request */}
      {/* 1 - we need to utilize an endpoint */}
      {/* 2 - if everything is okay, then parse the data, or else throw an error */}
      {/* 3 - do something with parsed data */}
      {/* 4 - handle the error */}

  const handleClick = () => {
    axios
    .get(endpoint) // utilize our endpoint
    .then((response) => {
      {
        /* do something with parsed data */
      }
      // console.log(response)
      setImage(response.data.message);
    })  // if everything is okay, then parse the data and we can do something with it
    .catch((err) => {
      console.log(`Error retrieving image: ${err}`)
    }); // handle the error
  };

  useEffect(() => {
    axios
    .get(endpoint)
    .then((response) => {
      setImage(response.data.message)
    })
    .catch((err) => {
      console.log(`Error retrieving image: ${err}`)
    }); // handle the error
  }, [image]);

  return (
    <>
    <h1>Dog Image React</h1>

    {/* read the documentation */}
    {/* dog.ceo API */}
    {/* need a default image */}
      {/* https://images.dog.ceo/breeds/beagle/n02088364_17689.jpg */}


    {/* Onload - get an initial image */}
    {/* user clicks a button, get a random image */}
    {/* use Axios for our HTTP request */}


      <div id="dog_image-container">
        <img src={image} alt="dog image" />
        <button type="submit" onClick={handleClick}>Click for Random Image</button>
      </div>
      </>
  );
};

export default App;