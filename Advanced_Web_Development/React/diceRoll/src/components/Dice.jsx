import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import { faDiceOne, faDiceTwo, faDiceThree, faDiceFour, faDiceFive, faDiceSix } from '@fortawesome/free-solid-svg-icons';
import { diceValues } from '../helper';

const diceIcons = {
  one: faDiceOne,
  two: faDiceTwo,
  three: faDiceThree,
  four: faDiceFour,
  five: faDiceFive,
  six: faDiceSix,
};

function Dice({ value }) {
  return <FontAwesomeIcon icon={diceIcons[diceValues[value]]} size="6x" />;
}

export default Dice;
