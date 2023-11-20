import "./App.css"
import JonArbuckle from "./assets/jon-arbuckle.png"
import FavoriteFoods from "./components/FavoriteFoods"
import GarfieldHates from "./components/GarfieldHates"
import {aboutJonArbuckle, garfieldFavorites, garfieldHates} from "./helpers";

const App = () => {
  return (
    <>
      <div className="body">
        <h1>About Jon Arbuckle</h1>
        <img src={JonArbuckle} alt="Jon Arbuckle" />
        <p>{aboutJonArbuckle}</p>
        <hr></hr>
        <FavoriteFoods garfieldFavorites = {garfieldFavorites}/>
        <GarfieldHates garfieldHates = {garfieldHates}/>
    </div>
  </>
  );
};

export default App;

