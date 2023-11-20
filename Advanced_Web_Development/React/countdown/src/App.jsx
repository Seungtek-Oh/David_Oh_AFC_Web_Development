import { useState } from "react";
import Wishlist from "./components/Wishlist";
// start of component
const App = () => {

  let wishlist = ["Puppy", "New Car", "World Peace"]

// set initial state
// useState() returns an array with two things:
// 1) initial value
// 2) and a function that allows us to change the values
const [days, setDays] = useState(300)
const [list, setList] = useState(wishlist)

// const handleClick = () => {
//   setDays(days-1)
// }

//   return (
//     <>
//     <h1>Countdown</h1>
//     <div>
//       <h1>my birthday is in {days} days.</h1>
//     </div>
//     <button onClick={handleClick}>Click Me</button>
//     </>
//   )
// }

// or try where you're only invoking the function once, within the onClick button. 
// The above method allows you to access it anywhere.

return (
  <>
  <h1>Countdown</h1>
  <div>
    <h1>my birthday is in {days} days.</h1>
  </div>
  <button onClick={() => setDays(days-1)}>Click Me</button>
  <Wishlist list={list} updateList={setList}/>
  
  </>
  )
}

export default App