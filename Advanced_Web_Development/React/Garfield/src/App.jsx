import JonArbuckle from "./assets/jon-arbuckle.png"
import "./App.css"
import FavoriteFoods from "./components/FavoriteFoods"
import Garfield from "./components/GarfieldHates"

// ready to use my favorites list
import { aboutJonArbuckle } from "./helpers"
import { garfieldFavorites } from "./helpers"
import { garfieldHates } from "./helpers"



const App = () => {
  return (
    <>
      <h1>About Jon Arbuckle</h1>
      <img src={JonArbuckle} alt="Jon Arbuckle" />
      <FavoriteFoods favorites={FavoriteFoods} />
      <Garfield garfield={Garfield} />
      <h2>{garfieldFavorites}</h2>
      <h2>{garfieldHates}</h2>
      <p> { aboutJonArbuckle} </p>
      </>
  );
};

export default App;