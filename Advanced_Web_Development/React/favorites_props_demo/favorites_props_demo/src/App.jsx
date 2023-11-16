import BullDog from "./assets/bulldog.jpeg"
import "./App.css"
import Favorites from "./components/Favorites";

// ready to use my favorites list
import {favorites} from "./helpers"


const App = () => {
  return (
    <>
      <h1> A few of my Favoritee things</h1>
      <img src={BullDog} alt="bulldog" />
      <Favorites favorites={favorites}/>
    </>
  );
};

export default App;