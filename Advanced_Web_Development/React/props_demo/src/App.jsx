// I want to use it
import Parent from "./Components/Parent"
import Child from "./Components/Child"

const App = () => {
  let kids = ["George", "Martha"];

  let result = kids.map((el) => {
    return <Child fname={el} />;
  });

  return (
    <>
    <h1>App Component</h1>
    <Parent mother="Judith" father="Carl" />
    {result}
    </>
  );
};

export default App;