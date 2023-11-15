import HelloWorld from "./assets/hello_world.jpeg"
import "./App.css"
import Favorites from "./components/Favorites"

// ready to use my favorites list
import { favorites } from "./helpers"


const App = () => {
  return (
    <>
      <h1>Advanced Web Development Course</h1>
      <img src={HelloWorld} alt="HelloWorld" />
      <Favorites favorites={favorites} />
      </>
  );
};

export default App;