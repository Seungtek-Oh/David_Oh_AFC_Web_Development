import { useState } from 'react';
import { getRandomNumber } from './helper';
import Dice from './components/Dice';
import './App.css';

let App = () => {
  const [diceValues, setDiceValues] = useState([0, 0]);
  const [rollTotal, setRollTotal] = useState(0);

  const rollDice = () => {
    const newDiceValues = [getRandomNumber(), getRandomNumber()];
    setDiceValues(newDiceValues);
    setRollTotal(newDiceValues[0] + newDiceValues[1] + 2);
  };

  return (
    <div>
      <h1>Roll of the Dice</h1>
    <div className="App">
      <div className="dice-container">
        <Dice value={diceValues[0]} />
        <Dice value={diceValues[1]} />
      </div>
      {rollTotal > 0 && <p>Roll equals {rollTotal}</p>}
      <button onClick={rollDice}>Click to Roll</button>
    </div>
    </div>
  );
};

export default App;
